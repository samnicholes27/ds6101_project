

# PACKAGES #####################################################################
library(tidyverse)
library(haven)


# IMPORT #######################################################################
# Imports a wide format version of the data with one person having multiple rows

meps_wide <- read_csv("00_data/raw/meps_00013.csv", show_col_types = FALSE)



# TIDY #########################################################################
#   1) Need to drop panels with incomplete follow-up periods
#   2) Need to collapse down to each person having a single row
#   3) Check collapsed data set
#   4) Subset to participants younger than 18 at start of observation and check
#   5) Create model variables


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

# 3) CHECKS -----------------------------------------------------------------------
# Checks for complete panels with a single row per person
stopifnot(nrow(meps_person) == n_distinct(w$MEPSID))      # one row per person
count(meps_person, PANEL, obs_pattern) # Complete panels, 2 years of follow-up

# If the extract has AGELAST_1/_2, the under-18 subset should again give
# 5792 / 1839 / 270 (both_years / yr1_only / yr2_only):
meps_person %>%
  filter(coalesce(AGELAST_1, AGELAST_2) < 18) %>%
  count(obs_pattern)



# 4) SUBSET TO > 18 ------------------------------------------------------------
# study participants should be younger than 18 at start of observation and can
# turn 18 during observation without being censored.

# Create 2 variables to determine recorded age during observation
meps_person <- meps_person %>%
  mutate(
    AGEFIRST = coalesce(AGELAST_1, AGELAST_2),        # age in first observed year
    AGEDOUT  = AGELAST_2 >= 18,                       # turned 18 by year 2? (NA if no year-2 row)
    NROWS    = (!is.na(RELYR_1)) + (!is.na(RELYR_2)), # number of observed years (1 or 2)
    in_cohort = AGEFIRST < 18                         # flag, keeps every row
  )

# Subset to those younger than 18 in first observed year
meps18 <- meps_person %>% filter(in_cohort)

# Checks to ensure > 18 years at start of observation
nrow(meps18)                      # 7901
table(meps18$obs_pattern)         # both_years: 5792, yr1_only: 1839, yr2_only: 270
table(meps18$AGEDOUT, useNA = "ifany")   # FALSE 5708, TRUE 354, NA 1839

names(meps18)


# 5) Create model variables ----------------------------------------------------

# Outcome
# Composite of 6 variables
# Coded: 1 = Yes; 0 = No
outcome_vars <- c("DELAYCOST","YBARCARE","YBARDENTAL","YBARMEDS","DELAYDTCST","DELAYRXCST")

meps18 <- meps18 %>%
  mutate(
    # Covariate
    # Year 1: any item Yes -> 1; all six answered No -> 0; otherwise NA
    FORGONE_YR1 = case_when(
      if_any(all_of(paste0(outcome_vars, "_1")), ~ .x %in% 2) ~ 1L,
      if_all(all_of(paste0(outcome_vars, "_1")), ~ .x %in% 1) ~ 0L,
      TRUE ~ NA_integer_),
    # Outcome
    # Year 2: any item Yes -> 1; all six answered No -> 0; otherwise NA
    FORGONE_YR2 = case_when(
      if_any(all_of(paste0(outcome_vars, "_2")), ~ .x %in% 2) ~ 1L,
      if_all(all_of(paste0(outcome_vars, "_2")), ~ .x %in% 1) ~ 0L,
      TRUE ~ NA_integer_)
  )


table(meps18$FORGONE_YR1, useNA = "ifany") # 0 = 7111; 1 = 366
table(meps18$FORGONE_YR2, useNA = "ifany") # 0 = 5652; 1 = 302
meps18 %>%
  filter(obs_pattern == "both_years") %>%
  count(FORGONE_YR1, FORGONE_YR2)


# Chronic Condition
table(meps18$CHSPECND_1, useNA = "ifany") # reported in year 1
table(meps18$CHSPECND_2, useNA = "ifany") # reported in year 2

condition_vars <- c("CHSPECND_1", "CHSPECND_2")

meps18 <- meps18 %>%
  mutate(
    CHSPECND_ANY = case_when(
      if_any(all_of(condition_vars), ~ .x %in% 2) ~ 1L,
      if_any(all_of(condition_vars), ~ .x %in% 1) ~ 0L,
      TRUE ~ NA_integer_)
    )

table(meps18$CHSPECND_ANY, useNA = "ifany")
table(meps18$CHSPECND_1, meps18$CHSPECND_2, useNA = "ifany")


# Insurance 

insurance_vars <- c("COVERTYPE_1", "COVERTYPE_2")

table(meps18$COVERTYPE_1, useNA = "ifany")
table(meps18$COVERTYPE_2, useNA = "ifany")
table(meps18$COVERTYPE_1, meps18$COVERTYPE_2, useNA = "ifany")

meps18 <- meps18 %>%
  mutate(
    COVERTYPE_BOTH = case_when(
      if_any(all_of(insurance_vars), ~ .x %in% 4)                            ~ 2L,  # ever uninsured
      !is.na(COVERTYPE_1) & !is.na(COVERTYPE_2) & COVERTYPE_1 == COVERTYPE_2 ~ 0L,  # same type both years
      !is.na(COVERTYPE_1) & !is.na(COVERTYPE_2) & COVERTYPE_1 != COVERTYPE_2 ~ 1L,  # switched, insured both years
      TRUE ~ NA_integer_)
  )


# How are variables coded? -----------------------------------------------------
vars <- c("DELAYCOST","YBARCARE","YBARDENTAL","YBARMEDS","DELAYDTCST","DELAYRXCST",
          "HINOTCOV","COVERTYPE",
          "CHSPECND" ,"CHPMED","CHPMCOND","CHPMCOND12M","CHMORCARE","CHMCCOND","CHMCCOND12M",
          "CHLIMCOND12M","CHTHERAPY","CHTHCOND","CHTHCOND12M","CHCNSL12M",
          "HEALTH","POVCAT","RACEA","HISPETH","USBORN")

meps18 %>%
  select(matches(paste0("^(", paste(vars, collapse = "|"), ")_[12]$"))) %>%
  mutate(across(everything(), as.numeric)) %>%
  pivot_longer(everything(), names_to = "var", values_to = "code") %>%
  count(var, code) %>%
  group_by(var) %>%
  summarise(codes = paste0(code, "=", n, collapse = ", "), .groups = "drop") %>%
  print(n = Inf, width = Inf)






