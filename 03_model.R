

# MODEL SPECIFICATION ##########################################################

model_insurance <- as.formula("FORGONE_YR2 ~ INSURANCE_1")
model_chronic <- as.formula("FORGONE_YR2 ~ CHRONIC_1")
model_cint <- as.formula("FORGONE_YR2 ~ CHRONIC_1*INSURANCE_1")
model_int <- as.formula("FORGONE_YR2 ~ CHRONIC_1*INSURANCE_1 + AGE_1 + SEX_1 + RACEETH + CPSFAMSIZE_1 + POVLEV_1")
model_noint <- as.formula("FORGONE_YR2 ~ CHRONIC_1 + INSURANCE_1 + AGE_1 + SEX_1 + RACEETH + CPSFAMSIZE_1 + POVLEV_1")





# MODEL FITTING ################################################################

# Crude Models -----------------------------------------------------------------

# Insurance
fit_insurance <- svyglm(model_insurance,
                        design = des_train,
                        family = quasibinomial())

summary(fit_insurance)


# Chronic Condition
fit_chronic <- svyglm(model_chronic,
                      design = des_train,
                      family = quasibinomial())

summary(fit_chronic)


# Interaction
fit_cint <- svyglm(model_cint,
                   design = des_train,
                   family = quasibinomial())

summary(fit_cint)




# Training Model ---------------------------------------------------------------

# Fit Model
fit_train <- svyglm(model_int,
                    design = des_train,
                    family = quasibinomial())

summary(fit_train)

# Check VIF
fit_u <- glm(formula(model_int), data = des_train, family = binomial)
car::vif(fit_u)   # watch for GVIF^(1/(2*df)) > ~2





fit_int <- svyglm(model_int,
                  design = des_cohort,
                  family = quasibinomial())


fit_noint <- svyglm(model_noint,
                    design = des_cohort,
                    family = quasibinomial())

summary(fit_int)

summary(fit_noint)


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



or_tab <- function(fit) {
  ci <- confint(fit)
  data.frame(
    term  = names(coef(fit)),
    OR    = exp(coef(fit)),
    lower = exp(ci[, 1]),
    upper = exp(ci[, 2]),
    p     = summary(fit)$coefficients[, 4],
    row.names = NULL
  )
}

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

