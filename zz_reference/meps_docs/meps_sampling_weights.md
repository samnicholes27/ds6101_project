---
title: Use of Sampling Weights with IPUMS MEPS (notes)
source_url: https://meps.ipums.org/meps/userNotes_weights.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
original_basis: AHRQ documentation for the 2014 MEPS Full Year Consolidated File (H-171)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording.
---

# Sampling Weights in MEPS-HC

Notes on how the MEPS-HC survey weights are built and which weight to use for which data, summarized from the IPUMS MEPS user note linked above. That note is adapted from AHRQ documentation for the 2014 Full Year Consolidated File (H-171), so details for other years may differ.

## 1. Overview

- **Target population:** the U.S. civilian, noninstitutionalized population for the survey year.
- **Where weights come from:** AHRQ supplies annual weights in the yearly Full Year Consolidated (FYC) data files.
- **What they support:** estimating totals, means, percentages, and rates, for both persons and families.

## 2. Which weight for which data (quick reference)

| Weight variable | Applies to | Who gets one |
|---|---|---|
| `PERWEIGHT` | Full-year person-level analysis | Each key, in-scope person who responded for the whole time they were in scope that year |
| `SAQWEIGHT` | Self-Administered Questionnaire (SAQ) data | Adults (18+) who completed the SAQ; exists from 2000 on |
| `DIABWEIGHT` | Diabetes Care Survey (DCS) data | People with an SAQ weight who are classified as having diabetes, age 18+; exists from 2000 on |
| `FOODWEIGHT` | Food Security Module variables | Based on the family weight (see section 6) |
| `VETWEIGHT` | Veterans Health (VSAQ) module | People with `PERWEIGHT` > 0 who completed the VSAQ and self-identified as veterans |

Use the weight that matches the data source of the variables you're analyzing. Mixing them, for example applying `PERWEIGHT` to SAQ items, would give estimates for a different population than the one intended.

## 3. Person weights (`PERWEIGHT`)

**Who gets one**
- One full-year person weight is assigned to each key, in-scope person who responded for the full period they were in scope.
- A key person either belonged to a responding NHIS household at interview time, or joined such a family later after previously being out of scope. Examples of the latter: newborns, and people returning from military service, an institution, or residence abroad.
- In scope means being part of the civilian, noninstitutionalized U.S. population.

**How the weight is built (four stages)**
1. **Panel weights.** Each of the two panels in a survey year is weighted separately. The process adjusts for nonresponse over time and calibrates to independent population totals. Calibration is done by raking to Current Population Survey (CPS) estimates on five variables: census region, MSA status (metropolitan or not), race/ethnicity (Hispanic; non-Hispanic Black; non-Hispanic Asian; other), sex, and age.
2. **Composite weight.** The two panel weights are combined by scaling each according to that panel's share of the combined sample size. This limits the variance when the two panels are pooled.
3. **Re-raking.** The composite weight is raked to the same CPS-based control totals.
4. **Poverty adjustment.** Once poverty status is derived from MEPS income variables, a further raking adds poverty status to the five variables above. The result is the final weight.

**Change over time**
- From the 2011 Full Year data on, MEPS switched to 2010-census-based CPS population estimates for poststratification and raking. The CPS itself began using 2010-census-based data in 2012.

## 4. Self-Administered Questionnaire weights (`SAQWEIGHT`)

- **Background:** the SAQ was added in 2000 and is completed by every adult (18+). Its target population is adults in the civilian, noninstitutionalized population at the time of data collection for rounds 2 and 4.
- **Construction:**
  - Start from the person weights and adjust for SAQ nonresponse. The adjustment uses region, MSA status, family size, marital status, education, health status, health insurance status, age, sex, and race/ethnicity.
  - Rake to CPS estimates for December of the survey year (before 2011), or to the 2010-census-based estimates (2011 and later). The control variables are the same as for the person weights, except that age categories exclude those under 18.
  - Two raking efforts are retained for the consolidated file, to stay consistent with how weights were computed in earlier years.
  - A final raking uses CPS estimates that also account for poverty status.

## 5. Diabetes Care Survey weights (`DIABWEIGHT`)

- The DCS was added to MEPS in 2000.
- The weight goes to adults (18+) who have an SAQ weight and are classified as having diabetes.

## 6. Food Security Module weight (`FOODWEIGHT`)

- AHRQ built it from the MEPS **family weights** created for the FYC public use files, which already adjust for nonresponse.
- The starting weight for each Reporting Unit (RU) is the weight of the corresponding MEPS family at the end of the calendar year.
- See the `FOODWEIGHT` page on IPUMS for the list of food security variables.

## 7. Veterans Health (VSAQ) weight (`VETWEIGHT`)

- AHRQ built it for the VSAQ data and assigned it to people with `PERWEIGHT` > 0 who completed the VSAQ and self-reported as veterans.
- **Identification process:** the RU respondent first named the members they believed to be veterans, using criteria borrowed from the American Community Survey (ACS). Everyone so named was asked to complete the VSAQ.
- **Eligibility:** the first VSAQ question asked respondents to self-identify as veterans (`ARMFEV`). A small percentage said no and were ineligible for the rest.
- IPUMS has separate documentation for the VSAQ module.

## Notes for this project

- **Counts vs. weighted estimates:** `meps_counts_by_year.csv` gives numbers of families and persons. Whether those are unweighted sample counts or weighted totals should be stated in its metadata. Weighted totals should land near U.S. civilian noninstitutionalized population size, which is far larger than the file's values (roughly 18,000-37,000 persons), so they look like **unweighted sample counts** (to be confirmed).
- **Persons in the counts file vs. `PERWEIGHT`:** `PERWEIGHT` exists only for key, in-scope persons who responded for their full in-scope period. If your counts include everyone ever in the sample, they will exceed the number of people with `PERWEIGHT` > 0. Find out which definition the counts use.
- **Pooling years:** this page does not say how to adjust weights when combining multiple survey years. Check AHRQ or IPUMS guidance before pooling.
- **Not covered here:** variance estimation (strata and PSU variables), and how weights behave across years after 2014.
