

# PACKAGES #####################################################################
library(tidyverse)
library(haven)
library(table1)
library(tableone)
library(survey)


# IMPORT #######################################################################
# Imports a wide format version of the data with one person having multiple rows

meps_wide <- read_csv("00_data/raw/meps_00015.csv", show_col_types = FALSE)
names(meps_wide)

# TIDY #########################################################################
#   1) Need to drop panels with incomplete follow-up periods
#   2) Need to collapse down to each person having a single row
#   3) Identify analytic subset: Younger than 18 at start of study, excludes newborns
#   4) Create outcome variable
#   5) Recode main independent variables for insurance and chronic conditions
#   6) Recode other covariates
#   7) Identify survey design variables and create survey object for svy() functions
#   8) Calculate attrition




# 1) SELECT PANELS -------------------------------------------------------------
# Panels 25-28 each have complete follow-up periods
# Panels 23-24 are incomplete panels
w <- meps_wide %>% filter(PANEL %in% 25:28)

# Checks to make sure incomplete panels are dropped (panels 23:24, columns _3 and _4)
stopifnot(all(is.na(w$RELYR_3)), all(is.na(w$RELYR_4)))   # fails if the assumption is wrong
w <- w %>% select(-matches("_[34]$"))                     # drop the empty columns, _3 or _4

# 2) COLLAPSE TO ONE ROW PER PERSON --------------------------------------------
# Each person has up to two rows (one per year of observation)
# Variables for year 1 will be NA for year 2
# Variables for year 2 will be NA for year 1
# Collapse based on NA values down to a single row per person
meps_person <- w %>% # Taking the first non-NA value per column per person merges them into one row.
  group_by(MEPSID) %>%
  summarise(across(everything(), ~ .x[!is.na(.x)][1]), .groups = "drop") %>%
  mutate(obs_pattern = case_when(
    !is.na(RELYR_1) & !is.na(RELYR_2) ~ "both_years",
    !is.na(RELYR_1)                   ~ "yr1_only",   # lost after year 1
    TRUE                              ~ "yr2_only"))  # first appeared in year 2


# Checks for complete panels with a single row per person
stopifnot(nrow(meps_person) == n_distinct(w$MEPSID))      # one row per person
count(meps_person, PANEL, obs_pattern) # Complete panels, 2 years of follow-up


# 3) IDENTIFY THE ANALYTIC SUBSET --------------------------------------------------
# Builds a data set for survey design analysis
# Analytic cohort is identified by column: in_cohort
meps_all <- meps_person %>%
  mutate(
    AGEFIRST  = coalesce(AGELAST_1, AGELAST_2),        # age in first observed year (clean age; AGE_1/AGE_2 contain codes like 996)
    AGEDOUT   = AGELAST_2 >= 18,                       # turned 18 by year 2? (NA if no year 2)
    NROWS     = (!is.na(RELYR_1)) + (!is.na(RELYR_2)), # number of observed years
    has_yr1   = !is.na(RELYR_1),                       # Has a line for RELYR1
    has_yr2   = !is.na(RELYR_2),                       # Has a line for RELYR2
    in_cohort = !is.na(AGEFIRST) & AGEFIRST < 18 &     # Identifies participants to be used in analysis: Younger than 18, exluding newborns
      !(!has_yr1 & AGEFIRST == 0)                      # Exclude newborns without first year
  )

# Checks n = 7699
sum(meps_all$in_cohort)
meps_all %>% filter(in_cohort) %>% count(obs_pattern)

# Check for newborns: AGEFIRST = 0, n = 0 with no first year
meps_all %>% filter(in_cohort, !has_yr1) %>% count(AGEFIRST)



# 4) CREATE OUTCOME VARIABLE ---------------------------------------------------

# Outcome and covariate: forgone care (composite of 6 items)
outcome_vars <- c("DELAYCOST", "YBARCARE", "YBARDENTAL", "YBARMEDS",
                  "DELAYDTCST", "DELAYRXCST")

meps_all <- meps_all %>%
  mutate(
    # Year 1: any item Yes -> 1; all six answered No -> 0; otherwise NA
    FORGONE_YR1 = labelled(
      case_when(
        if_any(all_of(paste0(outcome_vars, "_1")), ~ .x %in% 2) ~ 1L,
        if_all(all_of(paste0(outcome_vars, "_1")), ~ .x %in% 1) ~ 0L,
        TRUE ~ NA_integer_),
      labels = c("No" = 0, "Yes" = 1),
      label  = "Any forgone/delayed care or medication due to cost, year 1"
    ),
    # Year 2 (outcome): same rule
    FORGONE_YR2 = labelled(
      case_when(
        if_any(all_of(paste0(outcome_vars, "_2")), ~ .x %in% 2) ~ 1L,
        if_all(all_of(paste0(outcome_vars, "_2")), ~ .x %in% 1) ~ 0L,
        TRUE ~ NA_integer_),
      labels = c("No" = 0, "Yes" = 1),
      label  = "Any forgone/delayed care or medication due to cost, year 2 (outcome)"
    )
  )

# check
table(as_factor(meps_all$FORGONE_YR1), useNA = "ifany")
table(as_factor(meps_all$FORGONE_YR2), useNA = "ifany")


# 5) RECODE MAIN INDEPENDENT VARIABLES -----------------------------------------

# CHSPECND: 0 = NIU, 1 = No, 2 = Yes, 9 = Unknown  -> NIU and Unknown set to NA
# COVERTYPE: 1 = Private, 2 = Medicaid/other public, 4 = Uninsured
meps_all <- meps_all %>%
  mutate(
    CHRONIC_1 = factor(
      case_when(CHSPECND_1 == 2 ~ "1",
                CHSPECND_1 == 1 ~ "0"),
      levels = c("0", "1"),
      labels = c("No condition", "Chronic condition")),
    INSURANCE_1 = factor(
      case_when(COVERTYPE_1 == 1 ~ "1",     # private
                COVERTYPE_1 == 2 ~ "2",     # public
                COVERTYPE_1 == 4 ~ "0"),    # uninsured
      levels = c("0", "1", "2"),
      labels = c("Uninsured", "Public", "Private"))
  )

# Checks: only the expected raw codes in the cohort, and the recode matches
meps_all %>% filter(in_cohort) %>% count(CHSPECND_1, CHRONIC_1)
meps_all %>% filter(in_cohort) %>% count(COVERTYPE_1, INSURANCE_1)


# 6) RECODE COVARIATES ---------------------------------------------------------
meps_all <- meps_all %>%
  mutate(
    # ---- SEX -> female (0 = male, 1 = female) ----
    # IPUMS coding: 1 = Male, 2 = Female (no missing codes in samples 20-24)
    SEX_1 = labelled(
      case_when(
        SEX == 1 ~ 0L,
        SEX == 2 ~ 1L,
        TRUE       ~ NA_integer_
      ),
      labels = c("Male" = 0, "Female" = 1),
      label  = "Sex"
    ),
    
    # ---- RACEA + HISPETH -> race_eth (0-4) ----
    RACEETH = labelled(
      case_when(
        HISPETH_1 == 10 & RACEA_1 == 100                    ~ 0L,  # White
        HISPETH_1 %in% c(20, 30, 40, 50, 60, 61, 70)        ~ 1L,  # Hispanic
        HISPETH_1 == 10 & RACEA_1 == 200                    ~ 2L,  # Black
        HISPETH_1 == 10 & RACEA_1 == 410                    ~ 3L,  # Asian
        HISPETH_1 == 10 & RACEA_1 %in% c(310, 420, 610:616) ~ 4L,  # Multiple/Other
        TRUE                                                ~ NA_integer_
      ),
      labels = c("White" = 0, "Hispanic" = 1, "Black" = 2,
                 "Asian" = 3, "Multiple/Other" = 4),
      label  = "Race/ethnicity (Hispanic takes priority; other groups are non-Hispanic)"
    ),
    
    # Factor versions for modeling (reference = first level: Male / White)
    female_f   = as_factor(SEX_1),
    race_eth_f = as_factor(RACEETH)
  )

# ---- Checks ----
table(meps_all$SEX, meps_all$SEX_1, useNA = "ifany")
table(as_factor(meps_all$RACEETH), useNA = "ifany")
table(meps_all$RACEA_1, meps_all$RACEETH, useNA = "ifany")
table(meps_all$HISPETH_1, meps_all$RACEETH, useNA = "ifany")



# 5) SURVEY DESIGN VARIABLES ---------------------------------------------------

# Missing year-2 weight -> 0: keeps the person in the design, adds nothing to estimates.
# Divide by 4 because 4 panels (25-28) are pooled.

# Check for NA and 0 in survey variables
survey_var_check <- meps_all %>%
  group_by(PANEL) %>%                                                    # audit each panel
  summarise(
    n                   = n(),                                           # count of people in panel
    psu1_missing        = sum(is.na(PSUPLD_1)),                          # missing year-1 pooled PSU
    psu2_missing        = sum(is.na(PSUPLD_2)),                          # missing year-2 pooled PSU
    strata1_missing     = sum(is.na(STRATAPLD_1)),                       # missing year-1 pooled stratum
    strata2_missing     = sum(is.na(STRATAPLD_2)),                       # missing year-2 pooled stratum
    psu_both_missing    = sum(is.na(PSUPLD_1) & is.na(PSUPLD_2)),        # no PSU in either year (coalesce() can't fix)
    strata_both_missing = sum(is.na(STRATAPLD_1) & is.na(STRATAPLD_2)),  # no stratum in either year (coalesce() can't fix)
    wt1_missing         = sum(is.na(PERWEIGHT_1)),                       # missing year-1 weight (no year-1 record)
    wt1_zero            = sum(PERWEIGHT_1 == 0, na.rm = TRUE),           # year-1 weight already 0 in file
    wt2_missing         = sum(is.na(PERWEIGHT_2)),                       # missing year-2 weight (will be set to 0)
    wt2_zero            = sum(PERWEIGHT_2 == 0, na.rm = TRUE),           # year-2 weight already 0 in file
    wt1_zero_wt2_pos    = sum(PERWEIGHT_1 == 0 & PERWEIGHT_2 > 0,
                              na.rm = TRUE),                             # zero year-1 weight but positive year-2 weight
    psu_match           = mean(PSUPLD_1 == PSUPLD_2, na.rm = TRUE),      # share with same PSU in both years (1 = matching)
    strata_match        = mean(STRATAPLD_1 == STRATAPLD_2, na.rm = TRUE) # share with same stratum in both years (1 = matching)
  )
survey_var_check


meps_all <- meps_all %>%
  mutate(
    PSUPLD    = coalesce(PSUPLD_1,    PSUPLD_2),
    STRATAPLD = coalesce(STRATAPLD_1, STRATAPLD_2),
    WEIGHT    = ifelse(is.na(PERWEIGHT_2), 0, PERWEIGHT_2 / 4),
    
    # Analytic sample: cohort member observed in BOTH years with a positive weight
    in_analysis = in_cohort & has_yr1 & has_yr2 & WEIGHT > 0
  )

# Checks: all three should be 0
meps_all %>%
  summarise(
    psu_na    = sum(is.na(PSUPLD)),
    strata_na = sum(is.na(STRATAPLD)),
    wt_na     = sum(is.na(WEIGHT))
  )

# Sample sizes
table(meps_all$in_analysis)
meps_all %>% filter(in_cohort) %>% summarise(n_cohort = n(), n_zero_wt = sum(WEIGHT == 0))


# 5) BUILD THE DESIGN OBJECT ON EVERYONE, THEN SUBSET --------------------------
# des_cohort is the analytic dataset

options(survey.lonely.psu = "adjust")   # adjust if a stratum has a single PSU

# Design object
des <- svydesign(
  ids     = ~PSUPLD,
  strata  = ~STRATAPLD,
  weights = ~WEIGHT,
  data    = meps_all,     
  nest    = TRUE
)

des_cohort <- subset(des, in_analysis) # Subset for children/teens


# 6) ATTRITION CHECK -----------------------------------------------------------
# Do children lost after year 1 differ from those with a full two years?
# Uses year-1 versions of the predictors, so the groups are compared fairly
# (has_yr2 = FALSE: lost after year 1; has_yr2 = TRUE: observed in both years)
attrition_check <- meps_all %>%
  filter(in_cohort, has_yr1) %>%
  group_by(has_yr2) %>%
  summarise(
    n             = n(),
    mean_age      = mean(AGEFIRST, na.rm = TRUE),
    pct_chronic_1 = mean(CHRONIC_1 == "Chronic condition", na.rm = TRUE),
    pct_private   = mean(INSURANCE_1 == "Private",   na.rm = TRUE),
    pct_public    = mean(INSURANCE_1 == "Public",    na.rm = TRUE),
    pct_uninsured = mean(INSURANCE_1 == "Uninsured", na.rm = TRUE),
    pct_forgone1  = mean(FORGONE_YR1 == 1, na.rm = TRUE)
  )

print(attrition_check, width = Inf)


attr_data <- meps_all %>% filter(in_cohort, has_yr1)

attr_tab <- CreateTableOne(
  vars       = c("AGEFIRST", "CHRONIC_1", "INSURANCE_1", "FORGONE_YR1"),
  strata     = "has_yr2",
  data       = attr_data,
  factorVars = c("CHRONIC_1", "INSURANCE_1", "FORGONE_YR1")
)

print(attr_tab, smd = TRUE, test = FALSE)   # SMDs, no p-values

# Overall attrition among children observed in year 1
attr_all <- meps_all %>%
  filter(in_cohort, has_yr1) %>%
  summarise(
    n_year1    = n(),
    n_lost     = sum(!has_yr2),
    attrition  = 100 * mean(!has_yr2),
    retention  = 100 * mean(has_yr2)
  )

# By panel (panel 25 started in 2020, so expect it to be higher)
attr_panel <- meps_all %>%
  filter(in_cohort, has_yr1) %>%
  group_by(PANEL) %>%
  summarise(
    n_year1   = n(),
    n_lost    = sum(!has_yr2),
    attrition = round(100 * mean(!has_yr2), 1)
  )

