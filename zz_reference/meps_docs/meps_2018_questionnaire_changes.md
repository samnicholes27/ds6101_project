---
title: Changes to the 2018 MEPS (notes)
source_url: https://meps.ipums.org/meps/userNotes_2018changes.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
original_basis: AHRQ questionnaire changes introduced in 2018
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording.
---

# Changes to the 2018 MEPS

In 2018 AHRQ made substantial changes to the MEPS questionnaire: sections were dropped, added, and modified. Variables built from those sections may not be comparable before and after 2018. These notes summarize the IPUMS MEPS user note linked above.

## 1. At a glance

| Area | What changed in 2018 | Comparability concern |
|---|---|---|
| Medical conditions | "Current condition" redefined; Conditions Enumeration (CE) section dropped | Condition prevalence counts differ across the break |
| Medical events | New Event Follow-Up (EF) section; repeat-visit rules changed | Event and expenditure counts may shift |
| Provider information | Provider details collected once; provider directory replaced by a lookup tool | Mostly questionnaire flow |
| Preventive care and health behaviors | New Additional Health Questions (AH) section and Preventive SAQ (PSAQ); several questions dropped | Some measures no longer exist |
| Health status and functional limits | Collected in fewer rounds; some items dropped | Timing and availability of measures |
| SAQ / PSAQ | Alternate by year (SAQ in odd years, PSAQ in even years) | Some SAQ-based measures not collected every year |
| Access to care | Delay-of-care reasons narrowed to cost only | Direct break in the series |
| Health insurance | New verification series; streamlined questions | Flow changes; possible effects on reporting |
| Child Health Supplement | Content areas now alternate years | Not every measure available every year |
| Income and assets | Skip logic added; assets reduced to two types | Fewer asset variables |
| Expenditures | Several collection changes (see section 9) | Expenditure comparisons across the break |
| Identifiers and missing codes | `DUPERSID` expanded; `-9` retired, `-15` introduced | Affects linking and recoding |

## 2. Medical conditions, illnesses, and injuries

- **The Medical Conditions file holds only "current" conditions.**
- **Before 2018 a condition counted as current if:** (1) it was a *priority condition* from the Priority Conditions Enumeration (PE) section that the person reported experiencing this year in the Conditions Enumeration (CE) section; (2) it was a priority condition with an associated medical event this year; or (3) it was a non-priority condition with an associated medical event this year.
- **Priority conditions** were designated in advance because of prevalence, cost, or policy relevance. Examples include cancer, diabetes, emphysema, high cholesterol, hypertension, ischemic heart disease, and stroke (long-term and life-threatening), plus arthritis and asthma (chronic and manageable). ADHD/ADD is the only mental health condition on the list. In the old CE section, respondents could also report minor conditions such as colds or headaches.
- **2018 change:** the CE section was eliminated. A condition is now current if (1) it's a priority condition from the PE section *with an associated medical event this year*, or (2) it's a non-priority condition reported as the reason for a medical event this year.
- **Consequence:** a priority condition now appears in the conditions file only if an event is tied to it in the year.
- **Timing nuance:** another IPUMS note (see `meps_conditions_events_prescriptions.md`) says the new rule starts with Panel 21 Round 5 and Panel 22 Round 3, the last rounds collected in 2017, not strictly with 2018 data. Likewise, diabetic supplies began being collected only in the prescription section from those same rounds.
- **The PE section was modified to fill the gap.** It first collects two summary assessments (physical health and mental health), then asks about priority conditions.
  - The two general-health questions are asked every round.
  - Priority-condition questions follow a different skip pattern: all questions in Round 1 for current RU members; again in Rounds 2 and 4, but only for new RU members.
  - In Round 3, current members are asked about conditions not already reported, and everyone 18+ is asked about joint pain and chronic bronchitis.
  - The "ever diagnosed with diabetes" question is now asked of all ages rather than only adults.
  - New follow-ups on asthma attacks and asthma medication for people reporting an asthma diagnosis.

## 3. Medical events

- A new **Event Follow-Up (EF)** section was added to reduce underreporting of lab-test visits and of hospital stays for childbirth.
- It is triggered when a household member reports a lab test (to establish whether it happened at the provider's office or as a separate lab event) or a hospital stay for a woman who gave birth (so stays are captured for both mother and baby).

## 4. Provider information

- To cut interview time and respondent burden, identifying information about a provider is now collected once, in the Provider Probes (PP) section.
- The Provider Directory section was dropped and replaced by a lookup tool that links to the provider's National Provider Identifier (NPI).
- Provider details are collected only the first time a visit to that provider is reported in the Outpatient Visits (OP) and Medical Provider Visits (MV) sections.

## 5. Preventive care and health behaviors reorganized

**New in 2018:** the Additional Health Questions (AH) section and the Preventive Self-Administered Questionnaire (PSAQ).

**AH section content:**
- Impact of physical or mental health problems on work attendance
- Smoking (including how often the person smokes cigarettes)
- Vigorous exercise
- Whether a reported condition is due to an accident or injury (formerly in the Accidents/Injuries and Conditions section)
- From the retired Preventive Care section: whether the person has lost all natural teeth, and whether they do moderate-to-vigorous activity for at least half an hour five or more times a week
- From the retired Disability Days section: two questions on missing work due to illness/injury or caring for someone else

**PSAQ changes:**
- It keeps questions on when the person last had a blood stool test, colonoscopy, and sigmoidoscopy, but the questions about the *reason* for each were dropped.
- The breast exam question was dropped; only whether the person had a mammogram in the last two years remains.

**Questions eliminated entirely:** frequency of dental check-ups; doctor advice to eat less high-fat food; doctor advice to exercise more; frequent aspirin use; seat belt use; and number of school days missed due to illness or injury.

## 6. Health status and functional limitations

- The Health Status section is now collected in Rounds 1-4 rather than all five.
- Limitations in activities of daily living (ADLs), instrumental ADLs (IADLs), and functional/activity limitations: Rounds 1 and 3 (previously also Round 5).
- Hearing and vision problems and disability status: Rounds 2 and 4.
- **Dropped:** whether the person is blind, uses a hearing aid, or wears eyeglasses or contacts.
- The work-absence questions moved into the new AH section.

## 7. Self-administered questionnaires

- The SAQ and the new Preventive SAQ (PSAQ) are fielded in Rounds 2 and 4, **alternating by year**: SAQ in odd years, PSAQ in even years.
- **SAQ covers:** satisfaction with care (CAHPS), health status (VR-12), non-specific psychological distress (K6), and depression screening (PHQ-2).
- **PSAQ covers:** preventive care, with separate female and male versions, and keeps VR-12, K6, and PHQ-2, so those three measures are still collected twice per panel.
  - Female version adds birth control, hysterectomy, mammogram, Pap/HPV tests, cervical and breast cancer history, and osteoporosis.
  - Male version adds colon and prostate cancer history and PSA testing.

## 8. Access to care, insurance, child health, income and assets

**Access to care**
- Questions about **delays in receiving care** now ask only about delays due to affordability or cost.
- Before 2018 respondents could choose among many reasons, including insurer disapproval, the doctor not accepting the plan, transportation problems, language, no time off work, not knowing where to go, being refused service, no child care, and lack of time.
- Provider information in this section is likewise collected only the first time a provider is reported.

**Health insurance**
- A new **Verification Series** runs when at least one household member has no public or private coverage during the whole reference period, to confirm the answer.
- Minor changes streamlined the Health Insurance Detail section.
- A new single-screen grid in the Time Period Covered Detail section helps identify similar coverage periods across household members.
- A single-screen grid in the Old Employment and Private Related section reduces cognitive burden.
- Some Public Insurance questions were reworded to reduce confusion.

**Child Health Supplement (CS)**
- Administered in Rounds 2 and 4. It has four content areas: special health care needs, child preventive care, the Columbia Impairment Scale (CIS), and CAHPS.
- Before 2018 all four were covered every year. Now: special needs every year; child preventive care in even years only; CIS and CAHPS in odd years only.
- Result: not every measure is available every year, but each is collected once per panel.

**Income and assets**
- The Income section uses earlier answers (marital status, household members' ages) to skip irrelevant questions about alimony and unemployment compensation.
- The Assets section now asks only about home ownership and retirement accounts.

## 9. Medical events and expenditures: smaller changes

1. **Repeat visit groups:** details are collected only for the first event in a group, and a group now needs two linked events instead of three.
2. **Dental (DN):** seven service groupings consolidated into five; new response category for flat orthodontia fees.
3. **Home Health (HH):** simpler provider type categories; encourages grouping visits.
4. **Prescribed Medications (PM):** new lookup function reduces manual entry of pharmacy addresses.
5. **Other Medical Expenses (OME):** asked every round instead of once a year, shortening recall periods.
6. **Charge Payment (CP):** no longer asks about reimbursements or expected payments.

## 10. Identifier and missing-code changes

- **`DUPERSID`** now begins with the two-digit panel number, so it uniquely identifies persons across panels, like the IPUMS-generated `MEPSID`.
- **Missing codes:** `-9 NOT ASCERTAINED` was retired and `-15 CANNOT BE COMPUTED` was introduced. IPUMS has a separate note on missing data codes: https://meps.ipums.org/meps/userNotes_missingDataCodes.shtml

## Notes for this project

- **Treat 2018 as a potential series break.** Any outcome built from the sections above (conditions, access to care, insurance verification, preventive measures, expenditures) should be checked for comparability before pooling years across 2017/2018.
- **If your outcomes involve access to care or insurance,** the delay-of-care change is the most direct break: pre-2018 "delayed care" can reflect many reasons, post-2018 only cost. Check how the variable you use is defined by year.
- **SAQ-based measures exist in only half the years after 2018.** The page does not say which weight applies to the PSAQ. Verify against AHRQ documentation before using it.
- **Identifier changes matter for linking.** Code that builds person IDs from `DUPERSID` across years should be tested around 2018.
- **Not covered by this page:** changes after 2018, and effects of these changes on estimates.
