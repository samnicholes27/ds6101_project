

# UNIVARIATE ANALYSES ----------------------------------------------------------


length(unique(meps18$MEPSID)) # total unique participants

table(meps18$NROWS)                  # expect 1: 2,109 and 2: 5,792 (as person-rows: 2,109 and 11,584)
meps18 %>% distinct(MEPSID, NROWS) %>% count(NROWS)   # persons, not rows


meps18_duplicates <- meps18 %>%
  group_by(MEPSID) %>%
  summarise(n_rows = n(),
            n_years = n_distinct(RELYR))


# Any participants with more than 1 observation per RELYR?
any(meps18_duplicates$n_rows != meps18_duplicates$n_years)
# > FALSE
# Each person only has 1 observation per RELYR


# Counts of participants with 1 or 2 rows
table(meps18_duplicates$n_rows)
# 4123 participants have 1 row (1 observation)
# 5792 participants have 2 rows (2 observations)


table(meps18$RELYR)

# Table for those who have RELYR = 1 only, RELYR = 2 only, RELYR = 1 and RELYR = 2





meps18 %>%
  group_by(MEPSID) %>%
  summarise(n_1 = any(RELYR == 1),
            n_2 = any(RELYR == 2)) %>%
  summarise(year_one_only = sum(n_1 & !n_2),
            year_two_only = sum(!n_1 & n_2),
            both          = sum(n_1 & n_2))



meps18 %>%
  group_by(MEPSID) %>%
  filter(any(RELYR == 1)) %>%
  summarise(has_y2   = any(RELYR == 2),
            y2_valid = any(RELYR == 2 & !is.na(DELAYCOST) & DELAYCOST >= 0)) %>%
  count(has_y2, y2_valid)











# ==============================================================================


# Remove duplicate rows per person (one row per person)
meps18_unique <- meps18[!duplicated(meps18$MEPSID), ]


table(meps18_unique$RELYR) # unique participants by year of follow-up
# RELYR = 1, entered study during 1st year of follow-up
# RELYR = 2, entered study during 2nd year of follow-up

# Counts by panel, panelyr (cohort)
table(meps18_unique$PANEL)
table(meps18_unique$PANELYR)

sum(meps18$AGEDOUT[meps18$RELYR == 2]) # counts of participants that turned 18 during follow-up


table(meps18$DELAYCOST, meps18$RELYR)
table(meps18_unique$DELAYCOST, meps18_unique$RELYR)

table(meps18$PANEL)


for (v in outcomes) {
  cat("\n=====", v, "=====\n")
  cat("\nAll rows (person-years):\n")
  print(table(meps18[[v]], meps18$RELYR, useNA = "ifany"))
  cat("\nFirst row per person:\n")
  print(table(meps18_unique[[v]], meps18_unique$RELYR, useNA = "ifany"))
}


meps18 %>%
  filter(RELYR == 2) %>%
  summarise(delaycst = sum(DELAYCOST == 2),
            ybarcare = sum(YBARCARE == 2),
            ybardental = sum(YBARDENTAL == 2),
            ybarmeds = sum(YBARMEDS == 2),
            delaydtcst = sum(DELAYDTCST == 2),
            delayrxcst = sum(DELAYRXCST == 2))




# Who are the NIUs?
meps18 |>
  mutate(niu = YBARCARE == 0) |>
  group_by(niu) |>
  summarise(n = n(),
            mean_age = mean(AGE, na.rm = TRUE),
            min_age = min(AGE, na.rm = TRUE),
            max_age = max(AGE, na.rm = TRUE))


# ------------------------------------------------------------------------------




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

# 5792 stayed through to RELYR = 2
# 1839 discontinued after RELYR = 1

table(meps18$PANEL, meps18$RELYR)


meps18_discontinued <- meps18 %>%
  group_by(MEPSID) %>%
  filter(any(RELYR == 1),
         PANEL %in% 25:28)
  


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

