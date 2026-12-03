

# VARIABLES --------------------------------------------------------------------
covariates <- c("AGE_1", "SEX_1", "RACEETH", "POVLEV_1", "CPSFAMSIZE_1") # Control for confounding
independent_vars <- c("CHRONIC_1", "INSURANCE_1") # Model will include interaction
predictors <- c(independent_vars, covariates)



# UNIVARIATE -------------------------------------------------------------------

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



# Outcome

# Forgone care, year 1
table(des_cohort$variables$FORGONE_YR1)



# Forgone care, year 2
table(des_cohort$variables$FORGONE_YR2)










# TABLE 1 ----------------------------------------------------------------------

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



summary()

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


