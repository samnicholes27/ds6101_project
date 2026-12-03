

# Two models, with and without interaction
model_int <- as.formula("FORGONE_YR2 ~ CHRONIC_1*INSURANCE_1 + AGE + SEX_1 + RACEETH + CPSFAMSIZE + POVLEV")
model_noint <- as.formula("FORGONE_YR2 ~ CHRONIC_1 + INSURANCE_1 + AGE + SEX_1 + RACEETH + CPSFAMSIZE + POVLEV")

svyglm(model_int,
       design = des_cohort,
       family = quasibinomial())