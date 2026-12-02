

table()

names(meps_all)
names(meps_wide)

length(names(meps_wide))
length(names(meps_all))

POVLEV
AGE
SEX
RACEA
REGIONMEPS
CPSFAMSIZE ########
COVERTYPE
CHSPECND

table(des_cohort$variables$CHRONIC_1) # DONE

table(des_cohort$variables$SEX)
table(des_cohort$variables$RACEA_1)
table(des_cohort$variables$REGIONMEPS_1)
table(des_cohort$variables$COVERTYPE_1)
table(des_cohort$variables$INSMMX_1)


x <- des_cohort$variables$INSMMX_1

nrow(des_cohort$variables)        # total cohort size
table(x, useNA = "ifany")         # shows the NA count
class(x)                          # numeric, factor, or haven_labelled?
attributes(x)                     # value labels, if it came from IPUMS via haven

summary(des_cohort$variables$AGE_1)
summary(des_cohort$variables$POVLEV_1)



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


