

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

dev_tab(fit_train)




# Main Effects
fit_train_noint <- svyglm(model_noint,
                          design = des_train,
                          family = quasibinomial())

summary(fit_train_noint)

or_tab(fit_train_noint)

AIC(fit_train_noint)

dev_tab(fit_train_noint)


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






# MODEL PREDICTION #############################################################

# TESTING DATA #################################################################

# outcome rate in training set
prev <- svymean(~FORGONE_YR2, des_train, na.rm = TRUE) # baseline rate/prevalence
prev



# Prediction - Interaction -----------------------------------------------------
pred_test_fit <- predict(fit_train,
                     newdata = des_test,
                     type = "response")


pred_test_df <- data.frame(pr_prob = as.numeric(pred_test_fit)) # predicted probabilities
summary(pred_test_df$pr_prob)          # what range are the probabilities in?

pred_test_df$pred_class <- as.integer(pred_test_df$pr_prob > prev[2]) # determine class 1 | 0 based on outcome rate in training set
mean(pred_test_df$pred_class) # predicted rate in testing set


              

# Confusion Matrix - Interaction -----------------------------------------------

# Predictors used in the model (everything in the formula except the outcome)
vars <- setdiff(all.vars(formula(fit_train)), "FORGONE_YR2")

# Rows with complete predictor data = rows that got a prediction
keep <- complete.cases(des_test$variables[, vars])
sum(keep)    # should equal 1695

# Align the actual outcomes to the predictions
pred_test_df$act_class <- as.integer(des_test$variables$FORGONE_YR2[keep] == "Yes")
sum(is.na(pred_test_df$act_class))     # how many missing outcomes
mean(pred_test_df$act_class, na.rm = TRUE)    # observed "Yes" rate in test (unweighted)

# Drop rows with a missing outcome before computing metrics
pred_eval <- pred_test_df[!is.na(pred_test_df$act_class), ]
nrow(pred_eval) # 1694, dropped 1

int_mat_tab <- table(Predicted = pred_eval$pred_class, Actual = pred_eval$act_class)

int_TP <- int_mat_tab["1", "1"]   # True positives
int_TN <- int_mat_tab["0", "0"]   # True negatives
int_FP <- int_mat_tab["1", "0"]   # False positives
int_FN <- int_mat_tab["0", "1"]   # False negatives

# Class Yes (1)
int_recall_yes    <- int_TP / (int_TP + int_FN) # sensitivity
int_precision_yes <- int_TP / (int_TP + int_FP) # positive predictive value

# Class No (0)
int_recall_no     <- int_TN / (int_TN + int_FP)   # specificity
int_precision_no  <- int_TN / (int_TN + int_FN)   # negative predictive value





# Prediction - Main Effects ----------------------------------------------------
pred_test_fit_noint <- predict(fit_train_noint,
                               newdata = des_test,
                               type = "response")

pred_test_df_noint <- data.frame(pr_prob = as.numeric(pred_test_fit_noint)) # predicted probabilities
summary(pred_test_df_noint$pr_prob)

pred_test_df_noint$pred_class <- as.integer(pred_test_df_noint$pr_prob > prev[2]) # cutoff = training outcome rate
mean(pred_test_df_noint$pred_class) # predicted rate in testing set




# Confusion Matrix - Main Effects ----------------------------------------------

# Predictors used in the model (everything in the formula except the outcome)
vars_noint <- setdiff(all.vars(formula(fit_train_noint)), "FORGONE_YR2")

# Rows with complete predictor data = rows that got a prediction
keep_noint <- complete.cases(des_test$variables[, vars_noint])
sum(keep_noint)                 # should equal nrow(pred_test_df_noint)
nrow(pred_test_df_noint)

# Align the actual outcomes to the predictions
pred_test_df_noint$act_class <- as.integer(des_test$variables$FORGONE_YR2[keep_noint] == "Yes")
sum(is.na(pred_test_df_noint$act_class))              # missing outcomes
mean(pred_test_df_noint$act_class, na.rm = TRUE)      # observed "Yes" rate in test (unweighted)

# Drop rows with a missing outcome before computing metrics
pred_eval_noint <- pred_test_df_noint[!is.na(pred_test_df_noint$act_class), ]
nrow(pred_eval_noint)

noint_mat_tab <- table(Predicted = pred_eval_noint$pred_class,
                       Actual = pred_eval_noint$act_class)
noint_mat_tab

noint_TP <- noint_mat_tab["1", "1"]   # True positives
noint_TN <- noint_mat_tab["0", "0"]   # True negatives
noint_FP <- noint_mat_tab["1", "0"]   # False positives
noint_FN <- noint_mat_tab["0", "1"]   # False negatives

# Class Yes (1)
noint_recall_yes    <- noint_TP / (noint_TP + noint_FN) # sensitivity
noint_precision_yes <- noint_TP / (noint_TP + noint_FP) # positive predictive value

# Class No (0)
noint_recall_no     <- noint_TN / (noint_TN + noint_FP) # specificity
noint_precision_no  <- noint_TN / (noint_TN + noint_FN) # negative predictive value



# MODEL COMPARISON #############################################################

# AIC
aic_int   <- AIC(fit_train)["AIC"]
aic_noint <- AIC(fit_train_noint)["AIC"]

# Log loss for deviance on testing data
logloss <- function(y, p) -mean(y * log(p) + (1 - y) * log(1 - p))
logloss_int   <- logloss(pred_eval$act_class,       pred_eval$pr_prob)
logloss_noint <- logloss(pred_eval_noint$act_class, pred_eval_noint$pr_prob)

# Null model log loss
p0 <- prev[2] # base rate 
nulllogloss <-(p0 * log(p0) + (1 - p0) * log(1 - p0))  # base rate log loss


# Deviance from training data
dev_int   <- dev_tab(fit_train)
dev_noint <- dev_tab(fit_train_noint)

# Table to compare interaction and main effects models
model_comp <- data.frame(
  Model          = c("Interaction", "Main effects"),
  AIC            = c(aic_int, aic_noint),
  Null_Deviance  = c(dev_int$null.dev, dev_noint$null.dev),
  Res_Deviance   = c(dev_int$res.dev,  dev_noint$res.dev),
  Dev_Explained  = c(dev_int$rat.dev,  dev_noint$rat.dev),
  Test_LogLoss   = c(logloss_int, logloss_noint),
  Recall_Yes     = c(int_recall_yes,    noint_recall_yes),
  Precision_Yes  = c(int_precision_yes, noint_precision_yes),
  Recall_No      = c(int_recall_no,     noint_recall_no),
  Precision_No   = c(int_precision_no,  noint_precision_no)
)

# Round for readability
model_comp[, -1] <- round(model_comp[, -1], 3)
model_comp

# Transposed table: metrics as rows, models as columns
model_comp_t <- t(model_comp[, -1]) |>
  `colnames<-`(model_comp$Model) |>
  as.data.frame() |>
  tibble::rownames_to_column("Metric")   # keeps the row names as a real column

saveRDS(model_comp_t, "model_comp.rds")




# FULL DATA FITTING ############################################################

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

