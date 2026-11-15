


# LIBRARIES --------------------------------------------------------------------
pak::pak(c("tidyverse",
           "haven"))



# IMPORT DATA ------------------------------------------------------------------

meps <- readr::read_csv("00_data/raw/meps_00009.csv")


# TIDY DATA --------------------------------------------------------------------


meps <- meps %>%
  dplyr::filter(PANEL %in% 25:28) %>% # Filter out incomplete panels
  dplyr::arrange(MEPSID, YEAR) %>% # Create 2 variables to determine recorded age during observation
  dplyr::group_by(MEPSID) %>%
  dplyr::mutate(AGEFIRST = first(AGELAST),      # age in first observed year
         AGEDOUT  = AGELAST >= 18,       # did participant turn 18 during observation?
         NROWS = n()) %>%                # count of rows per person
  dplyr::ungroup()


# Subset those who were younger than 18 in first observed year
meps18 <- meps %>%
  dplyr::filter(AGEFIRST < 18)           # restrict to first recorded age < 18


# Complete panels only checks
table(meps$PANEL, meps$YEAR)             # each panel: exactly two consecutive years
table(meps18$PANEL, meps18$YEAR)


table(meps18$PANEL, meps18$NROWS)   # 2 = observed both years, 1 = one year only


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
outcomes <- c("DELAYCOST", "YBARCARE", "YBARDENTAL", "YBARMEDS",
              "DELAYDTCST", "DELAYRXCST")

outcome_labels <- c(
  DELAYCOST  = "Medical care delayed due to cost, past 12 months",
  YBARCARE   = "Needed but couldn't afford medical care, past 12 months",
  YBARDENTAL = "Needed but couldn't afford dental care, past 12 months",
  YBARMEDS   = "Needed but couldn't afford prescription medicines, past 12 months",
  DELAYDTCST = "Dental care delayed due to cost, past 12 months",
  DELAYRXCST = "Delayed getting prescription medicine due to cost, past 12 months"
)


table(meps$PANEL, meps$PANELYR)


