


# LIBRARIES --------------------------------------------------------------------
pak::pak(c("tidyverse",
           "haven"))
library(tidyverse)
library(haven)


# IMPORT DATA ------------------------------------------------------------------

meps <- readr::read_csv("00_data/raw/meps_00011.csv")


# TIDY DATA --------------------------------------------------------------------
# Prepare analytic data set by recoding and creating variables and subsetting participants (childen and teens < 17 years)

meps <- meps %>% # prepare original data set 
  dplyr::filter(PANEL %in% 25:28) %>%             # Filter out incomplete panels
  dplyr::arrange(MEPSID, YEAR) %>%                # Create 2 variables to determine recorded age during observation
  dplyr::group_by(MEPSID) %>%
  dplyr::mutate(AGEFIRST = first(AGELAST),        # Age in first observed year
         AGEDOUT = AGELAST >= 18,                 # Did participant turn 18 during observation?
         NROWS = n()) %>%                         # Count of rows per person
  dplyr::ungroup()


# Subset those who were younger than 18 in first observed year to create analytic data set
meps18 <- meps %>%
  dplyr::filter(AGEFIRST < 18)          # restrict to first recorded age < 18


# Complete panels checks
table(meps$PANEL, meps$YEAR)             # each panel: exactly two consecutive years
table(meps18$PANEL, meps18$YEAR)
table(meps18$PANEL, meps18$NROWS)   # 2 = observed both years, 1 = one year only


# Create Outcome Variables

outcome_vars <- c("DELAYCOST", "YBARCARE", "YBARDENTAL", "YBARMEDS",
                  "DELAYDTCST", "DELAYRXCST")

meps18 <- meps18 %>%
  mutate(
    # helper flags (as.numeric strips IPUMS value labels so the comparison is on raw codes)
    .any_yes = if_any(all_of(outcome_vars), ~ as.numeric(.x) %in% 2),  # any item = Yes
    .all_no  = if_all(all_of(outcome_vars), ~ as.numeric(.x) %in% 1),  # every item = No
    
    .forgone = case_when(
      .any_yes ~ 1L,          # at least one Yes -> forgone care
      .all_no  ~ 0L,          # all six answered No -> no forgone care
      TRUE     ~ NA_integer_  # otherwise unknown/NIU/mixed missing -> NA
    ),
    
    FORGONE_YR1 = if_else(RELYR == 1, .forgone, NA_integer_), # Experienced forgone care in first year
    FORGONE_YR2 = if_else(RELYR == 2, .forgone, NA_integer_) # Experienced forgone care in second year
  ) %>%
  select(-.any_yes, -.all_no, -.forgone) # remove helper flags


# Tables to check counts for outcome variables

table(meps18$RELYR, meps18$FORGONE_YR1, useNA = "ifany")
table(meps18$RELYR, meps18$FORGONE_YR2, useNA = "ifany")

lapply(meps18[outcome_vars], function(x) table(as.numeric(x), useNA = "ifany"))






# DESCRIBE DATA ----------------------------------------------------------------


# Variable information
varnames <- names(meps)


# ------------------------------------------------------------------------------

# MEPSID - unique individual identifier
# PANEL - the panel number (cohort number)
# PANELYR - the year the panel started
# RELYR - the count of the year in the panel, 1 = year one; 2 = year two; ...


# ------------------------------------------------------------------------------
# Outcomes
# cost-related barrier outcomes; coverage outcome included for the loss-of-coverage question


outcome_labels <- c(
  DELAYCOST  = "Medical care delayed due to cost, past 12 months",
  YBARCARE   = "Needed but couldn't afford medical care, past 12 months",
  YBARDENTAL = "Needed but couldn't afford dental care, past 12 months",
  YBARMEDS   = "Needed but couldn't afford prescription medicines, past 12 months",
  DELAYDTCST = "Dental care delayed due to cost, past 12 months",
  DELAYRXCST = "Delayed getting prescription medicine due to cost, past 12 months"
)


table(meps$PANEL, meps$PANELYR)


forgone_vars <- c("DELAYCOST", "YBARCARE", "YBARDENTAL",
                  "YBARMEDS", "DELAYDTCST", "DELAYRXCST")

lapply(meps18[forgone_vars], function(x) table(as.numeric(x), useNA = "ifany"))


