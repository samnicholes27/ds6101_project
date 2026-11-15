



table(meps$PANEL, meps$YEAR)    # calendar years each panel is observed in
table(meps$PANEL, meps$RELYR)   # relative year 1 vs 2 within the panel


person_cov <- meps %>%
  group_by(MEPSID, PANEL) %>%
  summarise(
    n_years  = n_distinct(YEAR),
    has_rel1 = any(RELYR == 1),
    has_rel2 = any(RELYR == 2),
    .groups = "drop"
  ) %>%
  mutate(coverage = case_when(
    has_rel1 & has_rel2 ~ "both years",
    has_rel1            ~ "year 1 only",
    has_rel2            ~ "year 2 only"
  ))

table(person_cov$PANEL, person_cov$coverage)
round(prop.table(table(person_cov$PANEL, person_cov$coverage), 1), 3)  # row %


rounds_per_person <- meps_round %>%
  group_by(MEPSID, PANEL) %>%
  summarise(n_rounds = n_distinct(ROUNDRD), .groups = "drop")

table(rounds_per_person$PANEL, rounds_per_person$n_rounds)




# OUTCOME

items <- c("DELAYCOST", "YBARCARE", "YBARDENTAL",
           "YBARMEDS", "DELAYDTCST", "DELAYRXCST")

# Step 1: check the raw codes (year-2 rows only)
meps18 %>%
  filter(RELYR == 2) %>%
  select(all_of(items)) %>%
  lapply(function(x) table(as_factor(x), useNA = "ifany"))

# Step 2: recode, then build the outcome
yes_code <- 2   # edit if Step 1 shows different codes
no_code  <- 1

outcome <- meps18 %>%
  filter(RELYR == 2) %>%
  mutate(across(all_of(items),
                ~ case_when(as.numeric(.x) == yes_code ~ 1L,
                            as.numeric(.x) == no_code  ~ 0L,
                            TRUE                       ~ NA_integer_),
                .names = "{.col}_b")) %>%
  rowwise() %>%
  mutate(
    n_yes = sum(c_across(ends_with("_b")) == 1, na.rm = TRUE),
    n_na  = sum(is.na(c_across(ends_with("_b")))),
    FORGONE_2YR = case_when(
      n_yes >= 1 ~ 1L,
      n_na == 0  ~ 0L,
      TRUE       ~ NA_integer_
    )
  ) %>%
  ungroup()

# Step 3: counts
outcome %>% count(FORGONE_2YR) %>% mutate(pct = round(100 * n / sum(n), 1))
outcome %>% distinct(MEPSID, FORGONE_2YR) %>% count(FORGONE_2YR)