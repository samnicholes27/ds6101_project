

# PACKAGES #####################################################################
library(tidyverse)
library(haven)
library(table1)
library(tableone)
library(survey)
library(gtsummary)
library(psych)

# SET SEED ---------------------------------------------------------------------
set.seed(2727)


# IMPORT #######################################################################
# Imports a wide format version of the data with one person having multiple rows

meps_wide <- read_csv("meps_00015.csv", show_col_types = FALSE)
names(meps_wide)

length(unique(meps_wide$MEPSID))

# TIDY #########################################################################
#   1) Need to drop panels with incomplete follow-up periods
#   2) Need to collapse down to each person having a single row
#   3) Identify analytic subset: Younger than 18 at start of study, excludes newborns
#   4) Create outcome variable
#   5) Recode main independent variables for insurance and chronic conditions
#   6) Recode other covariates
#   7) Identify survey design variables and create survey object for svy() functions
#     7b) Train and test data split
#   8) Build design objects: full cohort, training data, testing data
#   9) Calculate attrition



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


# 3) IDENTIFY THE ANALYTIC SUBSET ----------------------------------------------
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

# Export processed data set of all participants
saveRDS(meps_all, "meps_all.rds")

# 4) CREATE OUTCOME VARIABLE ---------------------------------------------------

# Outcome and covariate: forgone care (composite of 6 items)
outcome_vars <- c("DELAYCOST", "YBARCARE", "YBARDENTAL", "YBARMEDS",
                  "DELAYDTCST", "DELAYRXCST")

meps_all <- meps_all %>%
  mutate(
    # Year 1: any item Yes -> 1; all six answered No -> 0; otherwise NA
    # Label: Any forgone/delayed care or medication due to cost, year 1
    FORGONE_YR1 = factor(
      case_when(
        if_any(all_of(paste0(outcome_vars, "_1")), ~ .x %in% 2) ~ "1",
        if_all(all_of(paste0(outcome_vars, "_1")), ~ .x %in% 1) ~ "0"),
      levels = c("0", "1"),
      labels = c("No", "Yes")),
    # Year 2 (outcome): same rule
    # Label: Any forgone/delayed care or medication due to cost, year 2 (outcome)
    FORGONE_YR2 = factor(
      case_when(
        if_any(all_of(paste0(outcome_vars, "_2")), ~ .x %in% 2) ~ "1",
        if_all(all_of(paste0(outcome_vars, "_2")), ~ .x %in% 1) ~ "0"),
      levels = c("0", "1"),
      labels = c("No", "Yes"))
  )

# check
table(meps_all$FORGONE_YR1, useNA = "ifany")
table(meps_all$FORGONE_YR2, useNA = "ifany")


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
      case_when(COVERTYPE_1 == 1 ~ "2",     # private
                COVERTYPE_1 == 2 ~ "1",     # public
                COVERTYPE_1 == 4 ~ "0"),    # uninsured
      levels = c("0", "1", "2"),
      labels = c("Uninsured", "Public", "Private"))
  )

# Checks: only the expected raw codes in the cohort, and the recode matches
meps_all %>% filter(in_cohort) %>% count(CHSPECND_1, CHRONIC_1)
meps_all %>% filter(in_cohort) %>% count(COVERTYPE_1, INSURANCE_1)


# 6) RECODE COVARIATES ---------------------------------------------------------
# Reference level for modeling = first level: Male / White
meps_all <- meps_all %>%
  mutate(
    # ---- SEX -> female (0 = male, 1 = female) ----
    # IPUMS coding: 1 = Male, 2 = Female (no missing codes in samples 20-24)
    SEX_1 = factor(
      case_when(
        SEX == 1 ~ "0",
        SEX == 2 ~ "1"),
      levels = c("0", "1"),
      labels = c("Male", "Female")),
    
    # ---- RACEA + HISPETH -> race_eth (0-4) ----
    # Label: Race/ethnicity (Hispanic takes priority; other groups are non-Hispanic)
    RACEETH = factor(
      case_when(
        HISPETH_1 == 10 & RACEA_1 == 100                    ~ "0",  # White
        HISPETH_1 %in% c(20, 30, 40, 50, 60, 61, 70)        ~ "1",  # Hispanic
        HISPETH_1 == 10 & RACEA_1 == 200                    ~ "2",  # Black
        HISPETH_1 == 10 & RACEA_1 == 410                    ~ "3",  # Asian
        HISPETH_1 == 10 & RACEA_1 %in% c(310, 420, 610:616) ~ "4"), # Multiple/Other
      levels = c("0", "1", "2", "3", "4"),
      labels = c("White", "Hispanic", "Black", "Asian", "Multiple/Other"))
  )

# ---- Checks ----
table(meps_all$SEX, meps_all$SEX_1, useNA = "ifany")
table(meps_all$RACEETH, useNA = "ifany")
table(meps_all$RACEA_1, meps_all$RACEETH, useNA = "ifany")
table(meps_all$HISPETH_1, meps_all$RACEETH, useNA = "ifany")



# 7) SURVEY DESIGN VARIABLES ---------------------------------------------------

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


# 7b) TRAIN / TEST SPLIT (by household) ----------------------------------------
# Siblings share a household, so whole households go to one side.
# Stratified on whether the household has any year-2 forgone-care event.

meps_all <- meps_all %>%
  mutate(
    HH_RAW = coalesce(DUID),          # adjust names to your grep result
    HH_ID  = paste(PANEL, HH_RAW, sep = "_")    # panel prefix guards against repeated IDs
  )
stopifnot(!anyNA(meps_all$HH_RAW))


split_tbl <- meps_all %>%
  filter(in_cohort) %>%
  group_by(HH_ID) %>%
  summarise(any_event = any(FORGONE_YR2 == "Yes", na.rm = TRUE), .groups = "drop") %>%
  group_by(any_event) %>%
  mutate(SPLIT = if_else(sample(n()) <= round(0.70 * n()), "train", "test")) %>%
  ungroup()

saveRDS(split_tbl, "split_tbl.rds")              # so the exact split can be reloaded

meps_all <- meps_all %>%
  left_join(select(split_tbl, HH_ID, SPLIT), by = "HH_ID") %>%
  mutate(
    in_train = in_analysis & SPLIT %in% "train",
    in_test  = in_analysis & SPLIT %in% "test"
  )

# Checks
meps_all %>% filter(in_analysis) %>% count(SPLIT)                # about 70/30
meps_all %>% filter(in_analysis) %>% count(SPLIT, FORGONE_YR2)   # events on each side
meps_all %>% filter(in_analysis) %>% group_by(HH_ID) %>%
  summarise(k = n_distinct(SPLIT)) %>% count(k)                  # k should be 1 for every household


# 8) BUILD THE DESIGN OBJECT ON EVERYONE, THEN SUBSET --------------------------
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

des_train <- subset(des, in_train)
des_test  <- subset(des, in_test)

saveRDS(des_train, "des_train.rds")
saveRDS(des_test,  "des_test.rds")

saveRDS(des_cohort, "des_cohort.rds") # Save analytic data set

length(des_cohort$variables$MEPSID)



# Design object that does not drop ~1800 children lost to follow-up
meps_all <- meps_all %>%
  mutate(
    # year-1 pooled weight (4 panels pooled)
    WEIGHT_Y1   = ifelse(is.na(PERWEIGHT_1), 0, PERWEIGHT_1 / 4),
    in_baseline = in_cohort & has_yr1 & WEIGHT_Y1 > 0
  )

# check: who is in the baseline cohort, by follow-up status
table(in_cohort = meps_all$in_cohort, in_baseline = meps_all$in_baseline)
meps_all %>% filter(in_baseline) %>% count(has_yr2)

des_all_y1 <- svydesign(ids = ~PSUPLD, strata = ~STRATAPLD, weights = ~WEIGHT_Y1,
                        data = meps_all, nest = TRUE)
des_base <- subset(des_all_y1, in_baseline)   # includes the lost children
length(des_base$variables$MEPSID)

saveRDS(des_base, "des_base.rds")


# 9) ATTRITION CHECK -----------------------------------------------------------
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
    pct_forgone1  = mean(FORGONE_YR1 == "Yes", na.rm = TRUE)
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

# Characteristics of those dropped from analysis -------------------------------
retained <- meps_all %>% filter(in_cohort, has_yr1, has_yr2)
nrow(retained)                                   # expect 5792

# who is in the design vs. not
retained <- retained %>% mutate(in_design = MEPSID %in% des_cohort$variables$MEPSID)
table(retained$in_design)                        # expect 5666 / 126

# profile the 126
dropped <- retained %>% filter(!in_design)
summary(dropped$PERWEIGHT_1)                       # zeros/NA?
dropped %>% summarise(across(c(<your outcome>, <predictors>, <covariates>, PSU, STRATA),
                             ~ sum(is.na(.))))


# 1. find the weight/design columns in your data
grep("weight|wt|psu|strata", names(meps_all), ignore.case = TRUE, value = TRUE)

# 2. NA counts for every column, dropped vs. kept
na_profile <- retained %>%
  group_by(in_design) %>%
  summarise(across(everything(), ~ sum(is.na(.x))), .groups = "drop") %>%
  tidyr::pivot_longer(-in_design, names_to = "var", values_to = "n_na") %>%
  tidyr::pivot_wider(names_from = in_design, values_from = n_na,
                     names_prefix = "in_design_") %>%
  filter(in_design_FALSE > 0) %>%
  arrange(desc(in_design_FALSE))

na_profile







