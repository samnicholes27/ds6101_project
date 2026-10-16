---
title: Collection of Information about Prescription Medications (notes)
source_url: https://meps.ipums.org/meps/userNotes_RX_medications.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording.
---

# Prescription Medication Data in MEPS

Notes on how MEPS collects, edits, and imputes prescription drug data, summarized from the IPUMS MEPS user note linked above. Companion notes: `meps_extract_structures.md`, `meps_glossary_key_concepts.md`.

## 1. Where the data come from

Prescription data come from **two sources**: the household interview (MEPS-HC) and a **pharmacy component survey**, which supplies expenditure details for the household's reported drugs.

**Household questionnaire (every round).** Respondents name any prescribed medication that they or their family members bought or otherwise obtained during the round. For each medication in each round, the interview recorded:
- whether free samples were received
- the health condition(s) the drug was prescribed for
- how many times it was obtained or purchased
- the date (year, month, day) the person first used it
- names, addresses, and types of the pharmacies that filled the household's prescriptions

Not all of this was released in the public-use files. IPUMS lists the available variables under the RX medicines menu.

## 2. Self-filers and non-self-filers (who reports the payments)

Respondents were asked whether they submit their own claim forms (**self-filers**) or their pharmacy does so automatically at purchase (**non-self-filers**).

| Group | Where charge and payment data came from |
|---|---|
| Non-self-filers | The pharmacy component survey (except insulin and diabetic supplies, which are collected in the household questionnaire) |
| Self-filers | The household questionnaire, because private third-party payments for their purchases would not appear in pharmacy records |
| Uninsured persons | Treated as non-self-filers (pharmacy files the claim at purchase) |
| "Don't know" respondents | Treated as self-filers |

**Diabetic supplies:** when items such as syringes and insulin were reported in the other medical supplies section, interviewers were directed to collect them in the prescription drug section, including charge and payment data.

## 3. The Pharmacy Component Survey

- Pharmacies named by households were contacted by telephone, but only if the person with the prescription had given **written permission** to release records. Signed forms were given to pharmacies before any request.
- Each pharmacy was told which participants had filled prescriptions there that year, and a computerized printout was sought.
- **Requested for each drug:** date filled, national drug code (NDC), drug name, strength, quantity (package size and amount dispensed), and payments by source.

## 4. The Prescribed Medicines File

- The approach was to use pharmacy component data to assign expenditure values to the household's drug mentions.
- The pharmacy component is a subcomponent of the Medical Provider Component (MPC). **Neither is designed to yield national estimates.** They serve mainly as an imputation source to supplement or replace household-reported expenditure data.

## 5. Editing and imputation of expenditures

- **Household-reported payment data** were kept, as far as reported, for events where charges and payments were collected from the household.
- **Matching:** for events with pharmacy data, a matching program linked pharmacy drug records to household drug mentions. Both files' drugs were coded from the medication names (and the NDC when available) to improve matches.
- **Pre-match editing:** considerable cleaning on both files to fix inconsistencies, fill missing values, and correct outliers on the pharmacy file.
- **Price outliers:** unit prices were compared with the drug's **average wholesale unit price (AWUP)**, found by linking the NDC to a proprietary database. Outliers were edited as needed.
- **Rule change in 2007:** from the 2007 data on, the outlier-detection rules changed. New thresholds were based on the distribution of retail unit price relative to AWUP in the 2007 MarketScan outpatient pharmaceutical claims database.

## 6. Confidentiality masking

- Some information on prescribed medicine records is **masked** when it poses a disclosure risk.
- **Examples of risky cases:** orphan drugs, drugs estimated to be used by fewer than 200,000 people, and drug names that reveal the pharmacy or respondent.
- An orphan drug is one for a rare disease or condition with little economic incentive for development or production; the source links an FDA page on rare diseases and the Orphan Drug Act.
- Variable descriptions explain how masked cases are handled.

## 7. Missing data

- Information from the pharmacy component and other proprietary databases is sometimes incomplete.
- The source provider deliberately left some fields missing because **they can be recovered through the NDC**. You can use the NDC to fill in what you need.
- See IPUMS's note on missing data codes: https://meps.ipums.org/meps/userNotes_missingDataCodes.shtml

## 8. Rounding

- **Person-level records are rounded to the nearest dollar; prescribed medicine records to the nearest penny.**
- Consequences:
  - Summing the medicine records to the person level will give values slightly different from the person-level summary variables.
  - The number of persons with expenditures for a given payment source can differ between the two kinds of records.

## 9. Round 3 processing

- Round 3 straddles the end of one calendar year and the start of the next, so AHRQ had to decide which year each Round 3 drug fill belongs to.
- **Criteria used:** how many times the respondent said they bought the drug in each year, the year they started taking it, the length of the person's round, the dates of the round, and the number of fills of that drug in the round.

## Notes for this project

- **Relevance:** this page matters only if your analysis uses prescription drug variables, such as prescription expenditures, fills, or medicine counts. It does not affect general sample or weighting questions.
- **Insurance link:** uninsured persons are processed as non-self-filers, so their prescription expenditure data come mainly from pharmacy records rather than household reports. Insurance status could therefore affect how expenditure values were obtained, not just their level. The page does not discuss the consequences for estimates.
- **Year-attribution caveat:** Round 3 fills are assigned to one calendar year by AHRQ's rules, so annual drug counts or expenditures depend on those decisions.
- **Extract structure (confirmed):** IPUMS states in its conditions/events/prescriptions note (see `meps_conditions_events_prescriptions.md`) that prescribed medicine records (record types `M` and `F`) are available only in hierarchical extracts.
- **Rounding:** do not expect person-level summaries built from medicine records to match published person-level totals exactly.
- **Comparability:** the 2007 outlier-rule change is a possible discontinuity for expenditure comparisons across 2006/2007, and the 2018 questionnaire change (a new lookup tool for pharmacy addresses) is another; see `meps_2018_questionnaire_changes.md`.
- **Not covered by this page:** the list of available variables (see the IPUMS RX menu), and how the expenditure imputation affects estimates.
