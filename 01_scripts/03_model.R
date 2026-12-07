

# Two models, with and without interaction
model_int <- as.formula("FORGONE_YR2 ~ CHRONIC_1*INSURANCE_1 + AGE_1 + SEX_1 + RACEETH + CPSFAMSIZE_1 + POVLEV_1")
model_noint <- as.formula("FORGONE_YR2 ~ CHRONIC_1 + INSURANCE_1 + AGE_1 + SEX_1 + RACEETH + CPSFAMSIZE_1 + POVLEV_1")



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






