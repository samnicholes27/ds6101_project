


# LIBRARIES --------------------------------------------------------------------
library(tidyverse)
library(haven)



# IMPORT DATA ------------------------------------------------------------------

meps <- readr::read_csv("00_data/raw/meps_00009.csv")


# TIDY DATA --------------------------------------------------------------------
# Create 2 variables to determine recorded age during observation
meps <- meps %>%
  arrange(MEPSID, YEAR) %>%
  group_by(MEPSID) %>%
  mutate(AGEFIRST = first(AGELAST),      # age in first observed year
         AGEDOUT  = AGELAST >= 18,       # did participant turn 18 during observation?
         NROWS = n()) %>%                # count of rows per person
  ungroup()


table(meps$DELAYCOST)

# Subset those who were younger than 18 in first observed year
meps18 <- meps %>%
  dplyr::filter(PANELYR >= 2020,         # restrict to participants who started no earlier than 2020
                AGEFIRST < 18)           # restrict to first recorded age < 18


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



meps18 %>%
  filter(RELYR == 2) %>%
  summarise(delaycst = sum(DELAYCOST == 2),
            ybarcare = sum(YBARCARE == 2),
            ybardental = sum(YBARDENTAL == 2),
            ybarmeds = sum(YBARMEDS == 2),
            delaydtcst = sum(DELAYDTCST == 2),
            delayrxcst = sum(DELAYRXCST == 2))


table(meps18$YBARCARE, useNA = "ifany")

# Who are the NIUs?
meps18 |>
  mutate(niu = YBARCARE == 0) |>
  group_by(niu) |>
  summarise(n = n(),
            mean_age = mean(AGE, na.rm = TRUE),
            min_age = min(AGE, na.rm = TRUE),
            max_age = max(AGE, na.rm = TRUE),
            zero_weight = sum(PERWT18F == 0, na.rm = TRUE))


# ------------------------------------------------------------------------------



table(meps18$RELYR) # count of participants by year in panel
table(meps18$PANEL) # count of participants by cohort 
table(meps18$PANELYR) # count of participants by calendar panel year
sum(meps18$AGEDOUT) # count of participants that turned 18 during observation
table(table(meps18$MEPSID)) # counts of participants with 1 or 2 rows
length(unique(meps18$MEPSID)) # total unique participants

# ------------------------------------------------------------------------------
# Why some participants have RELYR = 2, but not RELYR = 1
# See if any newborns entered the panel during 2 year

meps18 %>%
  group_by(MEPSID) %>%
  filter(!any(RELYR == 1)) %>%
  summarise(PANEL = first(PANEL), age0 = first(AGEFIRST), .groups = "drop") %>%
  count(age0)

# 202 newborns (AGEFIRST = 0) entered panel during RELYR = 2
# 68 children (AGEFIRST > 0) don't have RELYR = 2


# ------------------------------------------------------------------------------
# How many participants have a valid response in an outcome variable?


validity_pattern <- map_dfr(outcomes, function(v) {
  meps18 %>%
    mutate(valid = .data[[v]] %in% c(1, 2)) %>%
    group_by(MEPSID) %>%
    summarise(rows = n(),
              y1 = any(valid & RELYR == 1),
              y2 = any(valid & RELYR == 2),
              .groups = "drop") %>%
    mutate(pattern = case_when(y1 & y2 ~ "both years",       # valid response in both panel years
                               y1      ~ "year 1 only",      # valid response in first panel year but not in second
                               y2      ~ "year 2 only",      # valid response in second panel year but not in first
                               TRUE    ~ "none valid")) %>%  # neither row has a valid response
    count(rows, pattern) %>%
    mutate(outcome = v)
}) %>%
  pivot_wider(names_from = pattern, values_from = n, values_fill = 0) %>%
  mutate(total = rowSums(across(c(`none valid`, `year 1 only`,
                                  `year 2 only`, `both years`))))

print(validity_pattern, width = Inf)


# Output Interpretation:

# ROWS
# rows = 1 - participant only has 1 row
# rows = 2 - participant has 2 rows

# COLUMNS
# none valid - no valid response in first or second panel year
# year 1 only - valid response only in the first panel year
# year 2 only - valid response only in the second panel year
# both years - valid response in both first and second panel year
# total - total count of participants with 1 or 2 rows

# EXAMPLE
# 3763 = DELAYCOST-year 1 only: Among those with 1 row in the data set, 3763 have a valid response in the first year only
# 17 = DELAYCOST-year 1 only: Among those with 2 rows, only the first row has a valid response in the first year only



table(table(meps18$MEPSID)) # denominators - matches total column in output
# denominator for participants with 1 row = 4123
# denominator for participants with 2 rows = 5792


# ------------------------------------------------------------------------------

# Of those who started with panel, who stayed? TRUE = stayed
meps18 %>%
  group_by(MEPSID) %>%
  filter(any(RELYR == 1), PANEL %in% 25:28) %>%
  summarise(stayed = any(RELYR == 2)) %>%
  count(stayed)


# Counts of participants by observation/follow-up status
meps18 %>%
  group_by(MEPSID) %>%
  summarise(PANEL = first(PANEL),
            has_yr1 = any(RELYR == 1),
            has_yr2 = any(RELYR == 2),
            .groups = "drop") %>%
  mutate(status = case_when(
    !has_yr1               ~ "second-year entrant (no year 1 row)",
    has_yr1 & has_yr2      ~ "completed both years",
    PANEL == 29            ~ "censored (panel 29, year 2 not in file)",
    TRUE                   ~ "dropout (panels 25-28, no year 2 row)")) %>%
  count(status)

