---
title: Analysis and Variance Estimation with MEPS (notes)
source_url: https://meps.ipums.org/meps/userNotes_variance.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
original_basis: AHRQ documentation for the 2014 MEPS Full Year Consolidated File (H-171)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording. The R code in the last section is NOT from the source page; it is an untested translation of the page's general approach.
---

# Analysis and Variance Estimation with MEPS

Notes on how to get correct standard errors and tests from MEPS-HC data, summarized from the IPUMS MEPS user note linked above. Companion notes: `meps_hc_sample_design.md` and `meps_sampling_weights.md`.

## 1. The core idea

- MEPS-HC is a complex, multistage probability sample with **stratification**, **clustering**, and **oversampling** of some groups (Black, Hispanic, and Asian, depending on year).
- **Weights fix the point estimates.** With the right weight, means, proportions, and similar estimates are correct.
- **Design variables fix the uncertainty.** Standard errors and tests are only correct if the strata and PSU (primary sampling unit) variables are used as well. This applies to annual estimates, pooled estimates, and multivariate (regression-type) estimates alike.

## 2. The three technical variables

| Role | Annual analysis | Pooled analysis (multiple years) |
|---|---|---|
| Weight | `PERWEIGHT`, `SAQWEIGHT`, or `DIABWEIGHT`, chosen by the universe of the variables analyzed | Same weight, **divided by the number of years pooled** |
| Strata | `STRATANN` | `STRATAPLD` |
| PSU | `PSUANN` | `PSUPLD` |

Details:
- **Weight choice:** the weight is the inverse probability of selection, adjusted for nonresponse and post-stratified on age, race/ethnicity, and sex. Match it to the data source (see `meps_sampling_weights.md`).
- **Why divide when pooling:** without division, estimates would add up across years. Dividing makes pooled estimates represent the **average annual population** over the pooled period.
- **PSUs before 2002:** variance PSUs were built independently each year, so annual PSU variables from different early years are not comparable. Use the pooled variables when combining years.
- According to the page's longitudinal section, IPUMS automatically includes all four design variables (`STRATANN`, `PSUANN`, `STRATAPLD`, `PSUPLD`) in every extract, so you don't need to request them.

## 3. Longitudinal analysis

- The original MEPS longitudinal panel files carry their own weights. They support estimates of **person-level change** across the two-year panel, and cross-sectional estimates for the two-year period or for either single year.
- **Two longitudinal weights:**
  - `LONGWT`: for most longitudinal variables from the household interview. Generalizes to the civilian noninstitutionalized population present throughout the panel period.
  - `LSAQWT`: for longitudinal variables from the SAQ or Preventive SAQ. Generalizes to adults 18 and older present throughout the panel period.
- **Gaps:** no longitudinal weights exist for the Diabetes Care Supplement, and none exist at the family level.
- **IPUMS limitation:** IPUMS MEPS does not currently integrate the longitudinal weights. You can merge IPUMS data to the original longitudinal files to get them. IPUMS has a separate user note on linking (https://meps.ipums.org/meps/userNotes_linking_to_MEPS.shtml).
- **Not every record will link.** Longitudinal panel files exclude people who weren't key and in scope, while the annual Full Year Consolidated files (the main source of IPUMS MEPS data) include them.
- **Useful selection variables:** `ALL5RD` (in scope with data collected in all five rounds), `YEARIND` (in both panel years or just one), and `DIED` (died during the panel).
- **Design variables in longitudinal files:** identical to the annual ones (`STRATANN`, `PSUANN`). For multiple pooled panels, use `STRATAPLD` and `PSUPLD`, and divide `LONGWT` or `LSAQWT` by the number of panels pooled to get average (not cumulative) estimates.

## 4. Specifying the design in software

The page gives example syntax for **Stata** (`svyset` then `svy:`), **SAS** (`PROC SURVEYMEANS` with `WEIGHT`, `STRATA`, `CLUSTER`), and **SAS-callable SUDAAN** (`PROC DESCRIPT` with `NEST` and `WEIGHT`). All three examples estimate a mean using `PERWEIGHT`, `STRATANN`, and `PSUANN`, and say to swap in other weight and design variables as appropriate. SAS and SUDAAN require sorting by strata and PSU first.

## 5. Subpopulations: do not subset the data

- **The pitfall:** dropping all cases outside your group of interest (or filtering with an `if` statement) still gives correct point estimates but can give **incorrect standard errors**, because it discards design information.
- **The fix:** keep the full dataset and use the software's subpopulation or domain feature. This yields estimates for the group while using the whole design for variance.
- **Examples on the page** (all use age 65 and over as the subpopulation):
  - Stata: the `subpop()` option on `svy`
  - SAS: a 0/1 indicator variable with the `DOMAIN` statement of `PROC SURVEYMEANS`
  - SUDAAN: the `SUBPOPN` statement

## 6. R equivalent (not from the source; untested)

```r
library(survey)

# Annual analysis
des <- svydesign(
  ids     = ~psuann,
  strata  = ~stratann,
  weights = ~perweight,
  data    = d,
  nest    = TRUE    # check: needed if PSU IDs repeat across strata
)
svymean(~var1, des)

# Subpopulation: subset the DESIGN object, never the data frame
svymean(~var1, subset(des, age >= 65))

# Pooled analysis (example: 3 years)
d$pooled_wt <- d$perweight / 3
des_pooled <- svydesign(
  ids = ~psupld, strata = ~stratapld, weights = ~pooled_wt,
  data = d, nest = TRUE
)
```

## Reference cited by the source

Agency for Healthcare Research and Quality (2016). MEPS HC-171, 2014 Full Year Consolidated Data File. https://meps.ahrq.gov/data_stats/download_data/pufs/h171/h171doc.pdf

## Notes for this project

- **Quick checklist for any analysis:** (1) pick the weight that matches the variables; (2) use `STRATANN`/`PSUANN`, or the pooled versions if combining years; (3) divide weights by the number of pooled years or panels; (4) subset the design object, never the data.
- **The counts file does not need any of this** if it's just a table of sample sizes. These rules apply once you analyze variables.
- **Not covered by this page:** variance estimation for ratios or complex statistics, handling of missing data, and how to choose among models.
