

# VARIABLES ####################################################################
covariates <- c("AGE_1", "SEX_1", "RACEETH", "POVLEV_1", "CPSFAMSIZE_1") # Control for confounding
independent_vars <- c("CHRONIC_1", "INSURANCE_1") # Model will include interaction
predictors <- c(independent_vars, covariates)



# UNIVARIATE ###################################################################

length(unique(des_train$variables$DUID)) # Households in training set

length(unique(des_test$variables$DUID)) # Households in testing set


# Age
psych::describe(des_cohort$variables$AGE_1)
hist(des_cohort$variables$AGE_1)

# Poverty Level
psych::describe(des_cohort$variables$POVLEV_1)
hist(des_cohort$variables$POVLEV_1)
quantile(des_cohort$variables$POVLEV_1) # unweighted quantiles
survey::svyquantile(~POVLEV_1, des_cohort, c(.25, .5, .75)) # weighted quantiles

# Family Size
psych::describe(des_cohort$variables$CPSFAMSIZE_1)
hist(des_cohort$variables$CPSFAMSIZE_1)

# Race/Ethnicity
table(des_cohort$variables$RACEETH)

# Chronic Conditions
table(des_cohort$variables$CHRONIC_1)

# Insurance
table(des_cohort$variables$INSURANCE_1)


# Forgone care, year 1
table(des_cohort$variables$FORGONE_YR1)

table(des_cohort$variables$DELAYCOST_1)
table(des_cohort$variables$YBARCARE_1)
table(des_cohort$variables$YBARMEDS_1)
table(des_cohort$variables$DELAYDTCST_1)
table(des_cohort$variables$YBARDENTAL_1)
table(des_cohort$variables$DELAYRXCST_1)


# Forgone care, year 2
table(des_cohort$variables$FORGONE_YR2)

table(des_cohort$variables$DELAYCOST_2)
table(des_cohort$variables$YBARCARE_2)
table(des_cohort$variables$YBARMEDS_2)
table(des_cohort$variables$DELAYDTCST_2)
table(des_cohort$variables$YBARDENTAL_2)
table(des_cohort$variables$DELAYRXCST_2)



# Descriptive table showing composites of FORGONE_YR2


# ---- 1. Setup ---------------------------------------------------------
items <- c(
  DELAYCOST_2  = "Medical care delayed due to cost",
  YBARCARE_2   = "Needed but couldn't afford medical care",
  YBARMEDS_2   = "Needed but couldn't afford prescriptions",
  DELAYDTCST_2 = "Dental care delayed due to cost",
  YBARDENTAL_2 = "Needed but couldn't afford dental care",
  DELAYRXCST_2 = "Prescription delayed due to cost"
)

# IPUMS MEPS coding: 1 = No, 2 = Yes (confirmed by your component counts)
yes_code <- 2
no_code  <- 1

# ---- 2. Build the composite from the six components --------------------
# Any Yes = 1; all six No = 0; anything else = NA.
# Stored as FORGONE_ANY so it can't collide with an existing FORGONE_YR2 column.
dat <- des_cohort$variables

yes_mat <- sapply(names(items), function(v) dat[[v]] == yes_code)
no_mat  <- sapply(names(items), function(v) dat[[v]] == no_code)

any_yes <- rowSums(yes_mat, na.rm = TRUE) > 0
all_no  <- rowSums(no_mat,  na.rm = TRUE) == length(items)

des_cohort <- update(des_cohort,
                     FORGONE_ANY = ifelse(any_yes, 1, ifelse(all_no, 0, NA)))

# ---- 3. One row per variable: n, weighted % Yes (95% CI) ---------------
summarize_item <- function(var, label, yes, no) {
  x <- des_cohort$variables[[var]]   # always read from the current design
  
  d <- update(des_cohort,
              ind = ifelse(x == yes, 1, ifelse(x == no, 0, NA)))
  est <- svymean(~ind, d, na.rm = TRUE)
  ci  <- confint(est)
  
  tibble(
    Measure             = label,
    `Yes (n)`           = sum(x == yes, na.rm = TRUE),
    `No (n)`            = sum(x == no,  na.rm = TRUE),
    `Missing/other (n)` = sum(!(x %in% c(yes, no))),
    `Weighted % Yes`    = sprintf("%.1f (%.1f–%.1f)",
                                  100 * coef(est), 100 * ci[1], 100 * ci[2])
  )
}

component_tbl <- imap_dfr(items, ~ summarize_item(.y, .x, yes_code, no_code))

composite_row <- summarize_item("FORGONE_ANY",
                                "Forgone care (year 2)", 1, 0)

# ---- 4. Assemble once, guard against duplicates -------------------------
final_tbl <- bind_rows(component_tbl, composite_row) |> distinct()
stopifnot(nrow(final_tbl) == length(items) + 1)

kable(final_tbl, align = c("l", rep("r", 4)),
      caption = "Components of the forgone-care outcome (Year 2)")

# ---- 5. Export for the .Rmd --------------------------------------------
saveRDS(final_tbl, "forgone_components_table.rds")
write.csv(final_tbl, "forgone_components_table.csv", row.names = FALSE)

# ---- 6. Optional: how many components each child endorsed ---------------
dat   <- des_cohort$variables
n_yes <- rowSums(sapply(names(items), function(v) dat[[v]] == yes_code), na.rm = TRUE)

overlap_tbl <- as.data.frame(table(`Components endorsed` = n_yes)) |>
  mutate(`%` = sprintf("%.1f", 100 * Freq / sum(Freq)))

kable(overlap_tbl,
      col.names = c("Components endorsed (0–6)", "n", "%"),
      caption = "Overlap among components (unweighted)")

# ---- 7. Sanity check against your original FORGONE_YR2 column -----------
if ("FORGONE_YR2" %in% names(dat)) {
  print(class(dat$FORGONE_YR2))
  print(table(orig = dat$FORGONE_YR2, rebuilt = dat$FORGONE_ANY, useNA = "ifany"))
}


# Inline references to table -------------------
num_item <- function(var, label, yes, no) {
  x <- des_cohort$variables[[var]]
  d <- update(des_cohort, ind = ifelse(x == yes, 1, ifelse(x == no, 0, NA)))
  est <- svymean(~ind, d, na.rm = TRUE)
  ci  <- confint(est)
  tibble(Measure = label,
         yes_n = sum(x == yes, na.rm = TRUE),
         no_n  = sum(x == no,  na.rm = TRUE),
         miss_n = sum(!(x %in% c(yes, no))),
         pct = 100 * coef(est), lo = 100 * ci[1], hi = 100 * ci[2])
}

final_num <- bind_rows(
  imap_dfr(items, ~ num_item(.y, .x, yes_code, no_code)),
  num_item("FORGONE_ANY", "Forgone care (year 2)", 1, 0)
)

saveRDS(final_num, "forgone_components_numeric.rds")



table(des_cohort$variables$CHRONIC_1, des_cohort$variables$INSURANCE_1)


# BIVARIATE BY FORGONE_YR2 #####################################################

dat <- des_cohort$variables
grp <- dat$FORGONE_YR2

# FUNCTIONS
# Continuous: summary stats and side-by-side histograms by group
cont_by <- function(v) {
  print(psych::describeBy(dat[[v]], group = grp))
  par(mfrow = c(1, nlevels(factor(grp))))
  for (lv in levels(factor(grp))) {
    hist(dat[[v]][grp == lv], main = paste(v, "| FORGONE_YR2 =", lv), xlab = v)
  }
  par(mfrow = c(1, 1))
}

# Categorical: counts, then column % (distribution within each FORGONE_YR2 group)
cat_by <- function(v) {
  t <- table(dat[[v]], grp, useNA = "ifany", dnn = c(v, "FORGONE_YR2"))
  print(t)
  print(round(100 * prop.table(t, 2), 1))
}

# Continuous -------------------------------------------------------------

# Age
cont_by("AGE_1")

# Poverty Level
cont_by("POVLEV_1")
tapply(dat$POVLEV_1, grp, quantile, na.rm = TRUE)   # unweighted quantiles
survey::svyby(~POVLEV_1, ~FORGONE_YR2, des_cohort, survey::svyquantile,
              quantiles = c(.25, .5, .75), ci = TRUE, vartype = c("se", "ci")) # weighted quantiles


qs <- c(.25, .5, .75)
povlev_q <- do.call(rbind, lapply(
  levels(factor(des_cohort$variables$FORGONE_YR2)),
  function(lv) {
    q  <- survey::svyquantile(~POVLEV_1,
                              subset(des_cohort, FORGONE_YR2 == lv),
                              quantiles = qs, ci = TRUE)
    ci <- confint(q)
    data.frame(
      FORGONE_YR2 = lv,
      quantile    = qs,
      estimate    = as.numeric(coef(q)),
      SE          = as.numeric(SE(q)),
      lower95     = as.numeric(ci[, 1]),
      upper95     = as.numeric(ci[, 2])
    )
  }
))
povlev_q[, 3:6] <- round(povlev_q[, 3:6], 2)
print(povlev_q, row.names = FALSE)


# Family Size
cont_by("CPSFAMSIZE_1")

# Categorical ------------------------------------------------------------

cat_by("RACEETH")
cat_by("CHRONIC_1")
cat_by("INSURANCE_1")

# Forgone care, year 1
for (v in c("FORGONE_YR1", "DELAYCOST_1", "YBARCARE_1", "YBARMEDS_1",
            "DELAYDTCST_1", "YBARDENTAL_1", "DELAYRXCST_1")) {
  cat("\n====", v, "====\n")
  cat_by(v)
}

# Forgone care, year 2
for (v in c("DELAYCOST_2", "YBARCARE_2", "YBARMEDS_2",
            "DELAYDTCST_2", "YBARDENTAL_2", "DELAYRXCST_2")) {
  cat("\n====", v, "====\n")
  cat_by(v)
}
# (FORGONE_YR2 itself is the stratifier, so its univariate table is dropped here.)

# TABLE 1 ######################################################################

# Safety check: stop if any name is missing from the design
missing_vars <- setdiff(predictors, names(des_cohort$variables))
stopifnot("Variables not found in des_cohort" = length(missing_vars) == 0)

# Summary statistics: continuous = mean (SD); categorical = n (%)
stats <- list(all_continuous()  ~ "{mean} ({sd})",
              all_categorical() ~ "{n} ({p}%)")

# Readable row labels
labs <- list(AGE_1        ~ "Age (years)",
             SEX_1        ~ "Sex",
             RACEETH      ~ "Race/ethnicity",
             POVLEV_1     ~ "Poverty level",
             CPSFAMSIZE_1 ~ "Family size",
             CHRONIC_1    ~ "Chronic condition (year 1)",
             INSURANCE_1  ~ "Insurance type (year 1)")

# Unweighted: sample counts, from the cohort rows inside the design
tbl_unw <- tbl_summary(
  des_cohort$variables,
  include   = all_of(predictors),
  statistic = stats,
  label     = labs,
  missing   = "ifany"
)

# Weighted: population estimates, using the survey design
tbl_w <- tbl_svysummary(
  des_cohort,
  include   = all_of(predictors),
  statistic = stats,
  label     = labs,
  missing   = "ifany"
)

# Table 1: side by side
table1 <- tbl_merge(
  list(tbl_unw, tbl_w),
  tab_spanner = c("**Unweighted (sample)**", "**Weighted (population)**")
)

table1


# TRAIN AND TESTING DATA SET BALANCE -------------------------------------------

outcome    <- "FORGONE_YR2"
predictors <- c("CHRONIC_1", "INSURANCE_1")
covariates <- c("AGEFIRST", "SEX_1", "RACEETH", "FORGONE_YR1")
model_vars <- c(predictors, covariates, outcome)

# Adjust wording to match your codebook
var_labels <- c(
  CHRONIC_1   = "Chronic condition, Year 1",
  INSURANCE_1 = "Insurance type, Year 1",
  AGEFIRST    = "Age at first observed year",
  SEX_1       = "Sex",
  RACEETH     = "Race/ethnicity",
  FORGONE_YR1 = "Forgone care, Year 1",
  FORGONE_YR2 = "Forgone care, Year 2 (outcome)"
)

bal_data <- meps_all %>%
  filter(in_analysis) %>%
  mutate(SPLIT = factor(SPLIT, levels = c("train", "test"),
                        labels = c("Training", "Testing")))

bal_fac <- model_vars[sapply(bal_data[model_vars],
                             function(x) is.factor(x) || is.character(x))]
setdiff(model_vars, bal_fac)   # should list only AGEFIRST; anything else is being treated as continuous

# Leakage check: no household on both sides of the split
stopifnot(
  bal_data %>% group_by(HH_ID) %>%
    summarise(k = n_distinct(SPLIT)) %>% pull(k) %>% max() == 1
)

# Helper: tableone -> clean, labeled data frame
tidy_tab1 <- function(tab, ...) {
  m <- print(tab, smd = TRUE, test = FALSE, showAllLevels = TRUE,
             printToggle = FALSE, noSpaces = TRUE, ...)
  rn     <- rownames(m)
  var    <- sub(" .*$", "", rn)        # variable name
  suffix <- sub("^[^ ]*", "", rn)      # " (mean (SD))" or " (%)"
  lab    <- ifelse(var %in% names(var_labels),
                   paste0(unname(var_labels[var]), suffix), rn)
  out <- data.frame(Characteristic = lab, m, row.names = NULL, check.names = FALSE)
  names(out)[names(out) == "level"] <- "Level"
  out$Characteristic[out$Characteristic == "n"] <- "N"
  out
}

# Unweighted: is the split itself balanced?
bal_tab <- CreateTableOne(vars = model_vars, strata = "SPLIT",
                          data = bal_data, factorVars = bal_fac)
bal_df  <- tidy_tab1(bal_tab, missing = TRUE)
knitr::kable(
  bal_df,
  caption = "Table 4: Characteristics by training/testing split (unweighted). Values are mean (SD) or n (%). SMD = standardized mean difference; < 0.10 indicates good balance."
)

# Household and event counts per side
bal_data %>%
  group_by(SPLIT) %>%
  summarise(children           = n(),
            households         = n_distinct(HH_ID),
            outcome_nonmissing = sum(!is.na(FORGONE_YR2)),
            events_yr2         = sum(FORGONE_YR2 == "Yes", na.rm = TRUE),
            pct_events         = round(100 * events_yr2 / outcome_nonmissing, 1))

# Survey-weighted version (weighted SMDs)
des_bal <- update(des_cohort,
                  SPLIT = factor(SPLIT, levels = c("train", "test"),
                                 labels = c("Training", "Testing")))
svy_bal <- svyCreateTableOne(vars = model_vars, strata = "SPLIT",
                             data = des_bal, factorVars = bal_fac)
svy_df  <- tidy_tab1(svy_bal)
svy_df$Characteristic[svy_df$Characteristic == "N"] <- "Weighted N"
knitr::kable(
  svy_df,
  caption = "Table XX: Characteristics by training/testing split (survey-weighted). N is the weighted population estimate."
)

# EXPORT TABLES FOR RMD ---------------------------------------------------------

# Capture the counts summary as an object (it was only printing before)
bal_counts <- bal_data %>%
  group_by(SPLIT) %>%
  summarise(children           = n(),
            households         = n_distinct(HH_ID),
            outcome_nonmissing = sum(!is.na(FORGONE_YR2)),
            events_yr2         = sum(FORGONE_YR2 == "Yes", na.rm = TRUE),
            pct_events         = round(100 * events_yr2 / outcome_nonmissing, 1))

dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)

# RDS keeps column types exactly; CSV is readable anywhere
saveRDS(list(unweighted = bal_df, weighted = svy_df, counts = bal_counts),
        "output/tables/split_balance.rds")




# ------------------------------------------------------------------------------


table(des_cohort$variables$CHRONIC_1)

table(des_cohort$variables$DELAYCOST_1, des_cohort$variables$CHRONIC_1)
table(des_cohort$variables$YBARCARE_1, des_cohort$variables$CHRONIC_1)
table(des_cohort$variables$YBARMEDS_1, des_cohort$variables$CHRONIC_1)
table(des_cohort$variables$DELAYDTCST_1, des_cohort$variables$CHRONIC_1)
table(des_cohort$variables$YBARDENTAL_1, des_cohort$variables$CHRONIC_1)
table(des_cohort$variables$DELAYRXCST_1, des_cohort$variables$CHRONIC_1)

table(des_cohort$variables$FORGONE_YR2, des_cohort$variables$CHRONIC_1)



table(des_cohort$variables$SEX_1)



table(des_cohort$variables$RACEETH)
table(des_cohort$variables$HISPETH_1)


table(des_cohort$variables$REGIONMEPS_1)
table(des_cohort$variables$INSURANCE_1)



x <- des_cohort$variables$INSMMX_1

nrow(des_cohort$variables)        # total cohort size
table(x, useNA = "ifany")         # shows the NA count
class(x)                          # numeric, factor, or haven_labelled?
attributes(x)                     # value labels, if it came from IPUMS via haven

summary(des_cohort$variables$AGE_1)
summary(des_cohort$variables$POVLEV_1)
head(des_cohort$variables$POVLEV_1, 20)




svytable(~SEX, des_cohort)


prop.table(svytable(~SEX, des_cohort))




unw <- table(des_cohort$variables$SEX)          # unweighted counts
wt  <- svytable(~SEX, des_cohort)               # weighted counts

data.frame(
  SEX      = names(unw),
  n_unwt   = as.vector(unw),
  pct_unwt = round(100 * prop.table(unw), 1),
  N_wt     = round(as.vector(wt)),
  pct_wt   = round(100 * prop.table(wt), 1)
)


