

# MODEL SPECIFICATION ##########################################################

# Single Covariates
model_insurance <- as.formula("FORGONE_YR2 ~ INSURANCE_1")
model_chronic <- as.formula("FORGONE_YR2 ~ CHRONIC_1")
model_cint <- as.formula("FORGONE_YR2 ~ CHRONIC_1*INSURANCE_1")
model_age <- as.formula("FORGONE_YR2 ~ AGE_1")
model_sex <- as.formula("FORGONE_YR2 ~ SEX_1")
model_raceth <- as.formula("FORGONE_YR2 ~ RACEETH")
model_famsz <- as.formula("FORGONE_YR2 ~ CPSFAMSIZE_1")
model_povlev <- as.formula("FORGONE_YR2 ~ POVLEV_1")

# Covariates only
model_cov <- as.formula("FORGONE_YR2 ~ AGE_1 + SEX_1 + RACEETH + CPSFAMSIZE_1 + POVLEV_1")

# Full model with and without interaction
model_int <- as.formula("FORGONE_YR2 ~ CHRONIC_1*INSURANCE_1 + AGE_1 + SEX_1 + RACEETH + CPSFAMSIZE_1 + POVLEV_1")
model_noint <- as.formula("FORGONE_YR2 ~ CHRONIC_1 + INSURANCE_1 + AGE_1 + SEX_1 + RACEETH + CPSFAMSIZE_1 + POVLEV_1")





# MODEL FITTING ################################################################

# Define function for OR table
or_tab <- function(fit) {
  ci <- confint(fit)
  sm <- summary(fit)$coefficients
  data.frame(
    term     = names(coef(fit)),
    coef     = round(coef(fit), 3),
    OR       = round(exp(coef(fit)), 3),
    SE       = round(sm[, 2], 3),              
    ci.lower = round(exp(ci[, 1]), 3),
    ci.upper = round(exp(ci[, 2]), 3),
    p        = round(sm[, 4], 3),
    row.names = NULL
  )
}


# Define function for Deviance table
dev_tab <- function(fit){
  null.dev  = round(fit$null.deviance, 3)
  res.dev   = round(fit$deviance, 3)
  rat.dev   = round(1 - fit$deviance / fit$null.deviance, 3)
  abs.dev   = res.dev - null.dev
  data.frame(
    null.dev = null.dev, 
    res.dev  = res.dev, 
    rat.dev  = rat.dev,
    abs.dev  = abs.dev
  )
}

# TRAINING - UNADJUSTED --------------------------------------------------------

models <- list(
  insurance = model_insurance,
  chronic   = model_chronic,
  cint      = model_cint,
  age       = model_age,
  sex       = model_sex,
  raceth    = model_raceth,
  famsz     = model_famsz,
  povlev    = model_povlev
)

fits <- lapply(models, function(f) {
  svyglm(f, design = des_train, family = quasibinomial())
})


lapply(fits, summary)

lapply(fits, or_tab)

lapply(fits, AIC)



# TRAINING - FULL MODELS -------------------------------------------------------

# Interaction
fit_train <- svyglm(model_int,
                    design = des_train,
                    family = quasibinomial())

summary(fit_train)

or_tab(fit_train)

AIC(fit_train)




fit_train$null.deviance # Null deviance
fit_train$deviance # Residual deviance
fit_train_dev <- 1 - fit_train$deviance / fit_train$null.deviance   # share of the null deviance explained

dev_tab(fit_train)

c("Null Deviance" = fit_train$null.deviance,
  "Res Deviance" = fit_train$deviance,
  "Share" = fit_train_dev)



# Main Effects
fit_train_noint <- svyglm(model_noint,
                          design = des_train,
                          family = quasibinomial())

summary(fit_train_noint)

fit_train_noint_aic <- AIC(fit_train_noint)
fit_train_noint_aic

fit_train_noint$null.deviance # Null deviance
fit_train_noint$deviance # Residual deviance
fit_train_noint_dev <- 1 - fit_train_noint$deviance / fit_train_noint$null.deviance   # share of the null deviance explained

c("Null Deviance" = fit_train_noint$null.deviance,
  "Res Deviance" = fit_train_noint$deviance,
  "Share" = fit_train_noint_dev)


# TABLE FOR ALL TRAINING MODELS ------------------------------------------------

# Named vector of labels (edit to match your variables)
var_labels <- c(
  INSURANCE_1  = "Insurance",
  CHRONIC_1    = "Chronic condition",
  AGE_1        = "Age",
  SEX_1        = "Sex",
  RACEETH      = "Race/ethnicity",
  CPSFAMSIZE_1 = "CPS Family size",
  POVLEV_1     = "Income to Poverty Level"
)

int_term  <- "CHRONIC_1:INSURANCE_1"
int_label <- "Chronic condition * Insurance"

# Helper: odds-ratio table, with significant rows (p < 0.05) in bold
tbl_or <- function(fit, include = NULL, alpha = 0.05, ...) {
  labs <- var_labels[names(var_labels) %in% all.vars(formula(fit))]
  if (!is.null(include)) labs <- labs[names(labs) %in% include]
  
  lab_list <- lapply(names(labs), function(v) {
    as.formula(paste0(v, " ~ '", labs[[v]], "'"))
  })
  
  has_int <- int_term %in% attr(terms(formula(fit)), "term.labels")
  if (has_int && (is.null(include) || int_term %in% include)) {
    lab_list <- c(lab_list, list(as.formula(paste0("`", int_term, "` ~ '", int_label, "'"))))
  }
  
  tbl <- if (is.null(include)) {
    tbl_regression(fit, exponentiate = TRUE, label = lab_list, ...)
  } else {
    tbl_regression(fit, exponentiate = TRUE, label = lab_list, include = include, ...)
  }
  
  # Bold OR, CI and p-value on significant rows
  tbl |>
    modify_table_styling(
      columns = c(estimate, ci, p.value),
      rows = !is.na(p.value) & p.value < alpha,
      text_format = "bold"
    )
}

# Unadjusted
# stack the single-variable models (excluding cint), then add
# only the interaction row from the cint model
unadj_list <- lapply(fits[names(fits) != "cint"], tbl_or)
unadj_int  <- tbl_or(fits$cint, include = int_term)

tbl_unadj <- tbl_stack(c(unname(unadj_list), list(unadj_int)))

tbl_train_noint <- tbl_or(fit_train_noint)
tbl_train_int   <- tbl_or(fit_train)

tbl_train <- tbl_merge(
  tbls = list(tbl_unadj, tbl_train_noint, tbl_train_int),
  tab_spanner = c("**Unadjusted**",
                  "**Full model, no interaction**",
                  "**Full model, with interaction**")
)

# Wald test for the interaction (training data) for the footnote
wald_int <- regTermTest(fit_train, ~ CHRONIC_1:INSURANCE_1, method = "Wald")
p_int <- format.pval(wald_int$p, digits = 3, eps = 0.001)

tbl_train_gt <- tbl_train |>
  as_gt() |>
  gt::tab_header(title = "Odds of Forgone Care, training data") |>
  gt::tab_source_note(paste0(
    "Survey-weighted quasibinomial ",
    "models fit to the training data. Unadjusted rows come from separate ",
    "single-predictor models; the interaction row in that column is adjusted ",
    "for the two main effects only. In the interaction model, the chronic ",
    "condition and insurance rows are conditional on the other variable's ",
    "reference level. Wald test for interaction: p ", p_int, "."))

tbl_train_gt




# TESTING MODEL ----------------------------------------------------------------

# Interaction
fit_test <- svyglm(model_int,
                   design = des_test,
                   family = quasibinomial())

summary(fit_test)
exp(coef(fit_test))

fit_test_aic <- AIC(fit_test)
fit_test_aic

fit_test$null.deviance # Null deviance
fit_test$deviance # Residual deviance
fit_test_dev <- 1 - fit_test$deviance / fit_test$null.deviance   # share of the null deviance explained

c("Null Deviance" = fit_test$null.deviance,
  "Res Deviance" = fit_test$deviance,
  "Share" = fit_test_dev)



# Main Effects
fit_test_noint <- svyglm(model_noint,
                   design = des_test,
                   family = quasibinomial())

summary(fit_test_noint)
exp(coef(fit_test_noint))

fit_test_noint_aic <- AIC(fit_test_noint)
fit_test_noint_aic

fit_test_noint$null.deviance # Null deviance
fit_test_noint$deviance # Residual deviance
fit_test_noint_dev <- 1 - fit_test_noint$deviance / fit_test_noint$null.deviance   # share of the null deviance explained

c("Null Deviance" = fit_test_noint$null.deviance,
  "Res Deviance" = fit_test_noint$deviance,
  "Share" = fit_test_noint_dev)


# TABLE FOR TESTING MODELS -----------------------------------------------------

tbl_test_noint <- tbl_or(fit_test_noint)
tbl_test_int   <- tbl_or(fit_test)

tbl_test <- tbl_merge(
  tbls = list(tbl_test_noint, tbl_test_int),
  tab_spanner = c("**Full model, no interaction**",
                  "**Full model, with interaction**")
)

# Wald test for the interaction (testing data) for the footnote
wald_int_test <- regTermTest(fit_test, ~ CHRONIC_1:INSURANCE_1, method = "Wald")
p_int_test <- format.pval(wald_int_test$p, digits = 3, eps = 0.001)

tbl_test_gt <- tbl_test |>
  as_gt() |>
  gt::tab_header(title = "Odds of Forgone Care, testing data") |>
  gt::tab_source_note(paste0(
    "Bold indicates p < 0.05. ",
    "Survey-weighted quasibinomial models fit to the testing data. ",
    "In the interaction model, the chronic condition and insurance rows ",
    "are conditional on the other variable's reference level. ",
    "Wald test for interaction: p ", p_int_test, "."))

tbl_test_gt



# FULL DATA --------------------------------------------------------------------

fit_int <- svyglm(model_int,
                  design = des_cohort,
                  family = quasibinomial())


fit_noint <- svyglm(model_noint,
                    design = des_cohort,
                    family = quasibinomial())

summary(fit_int)
AIC(fit_int)

summary(fit_noint)
AIC(fit_noint)


fit_int %>%
  tbl_regression(exponentiate = TRUE) %>%
  add_global_p() %>%
  add_n(location = "level") %>% # Adds sample sizes per category
  bold_p()


fit_noint %>%
  tbl_regression(exponentiate = TRUE) %>%
  add_global_p() %>%
  add_n(location = "level") %>% # Adds sample sizes per category
  bold_p()





or_tab(fit_noint)
or_tab(fit_int)



 #---------------------------------------------------


fit_int <- svyglm(model_int,
                  design = des_base,
                  family = quasibinomial())

fit_noint <- svyglm(model_noint,
                    design = des_base,
                    family = quasibinomial())

summary(fit_int)

summary(fit_noint)


or_tab(fit_noint)
or_tab(fit_int)




# ------------------------------------------------------------------------------

# 1. Unweighted cell counts: chronic x insurance x outcome (analysis subset only)
d <- subset(des_cohort$variables, in_analysis)   # or model.frame(fit_int)
with(d, table(INSURANCE_1, CHRONIC_1, FORGONE_YR2, useNA = "ifany"))

# 2. Same cells, weighted
svytable(~ INSURANCE_1 + CHRONIC_1 + FORGONE_YR2, des_cohort)

# 3. Weighted outcome prevalence within each insurance x chronic cell
svyby(~ FORGONE_YR2, ~ INSURANCE_1 + CHRONIC_1, des_cohort, svymean, na.rm = TRUE)

# 4. Design degrees of freedom (survey CIs use t with these df)
degf(des_cohort)
length(unique(d$VARPSU)); length(unique(d$VARSTR))   # use your actual PSU/strata names


d$PUBPRIV <- factor(ifelse(d$INSURANCE_1 == "Uninsured", NA, as.character(d$INSURANCE_1)))

