---
title: Accessing MEPS Condition, Event, and Prescribed Medicine Records through IPUMS (notes)
source_url: https://meps.ipums.org/meps/userNotes_conditioneventpmed.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. The linking steps are condensed; consult the source page (and the IPUMS-provided Stata and R linking scripts it links) before writing merge code.
---

# Condition, Event, and Prescribed Medicine Records

Notes on the record-level data in IPUMS MEPS (conditions, medical events, prescription fills), how those definitions changed over time, and how to link the records, summarized from the IPUMS user note linked above. Companion notes: `meps_extract_structures.md`, `meps_prescription_medications.md`, `meps_2018_questionnaire_changes.md`.

## 1. Record types and where they live

In the household interview, family respondents report medical conditions, events, and prescriptions for each family member. AHRQ turns these into condition, event, and prescribed medicine files. IPUMS offers them as record types distinguished by the `RECTYPE` variable:

| `RECTYPE` | Record | What one record is |
|---|---|---|
| `P` | Person | One person-year (annual variables) |
| `R` | Round | One interview round |
| `X` | Condition | One reported medical condition |
| `E` | Event | One medical event (see section 4) |
| `J` | Condition-event link | A link between conditions and events (or Rx) |
| `M` | Medication-round | One prescribed medicine in one round |
| `F` | Medication-round fill | One fill or refill of a prescribed medicine |
| `K` | Event-medication-round link | A link between prescriptions and events |

**All condition, event, and prescribed-medicine records are available only in hierarchical extracts** (see `meps_extract_structures.md`).

## 2. Conditions (`X` records)

**What conditions data can and can't tell you.** They support estimates of **treated prevalence**. They should not be used to estimate disease prevalence, health conditions in the population, or mortality and morbidity (per AHRQ's documentation for the 2010 conditions file).

### Which conditions are included ("current conditions") changed three times

| Period | Condition is included if... |
|---|---|
| **1996-2006, and Panel 11 in 2007** | It is linked to a medical event or prescribed medicine during the calendar year, **or** it is a priority condition, **or** it was reported in the current year. "Reported in the current year" means: reported in Rounds 1 or 2 in relative year 1; reported in Rounds 4 or 5 in relative year 2; or reported in Round 3 and either due to an accident or injury, or more than 50% of the person's Round 3 reference period fell in the calendar year, or (in relative year 2) not reported on the previous calendar year's file. |
| **Panel 12 in 2007, and 2008-2017** | It is linked to a medical event or prescribed medicine during the calendar year, **or** the person is currently experiencing it. "Currently experiencing" means the condition was selected in the Condition Enumeration section, or, for priority conditions, the age of diagnosis is before the end of the calendar year or unknown. |
| **From Panel 21 Round 5 and Panel 22 Round 3** (the last round collected in 2017 for each) | **Only** if linked to an event or prescribed medicine during the calendar year. Priority conditions without such a link are still captured on the person-level data (the source gives `CHEARTDIEV` and `DIABETICEV` as examples). |

These changes alter the number of condition records and affect trend analyses.

### Coding changed: ICD-9-CM to ICD-10-CM
- **1996-2015:** ICD-9-CM diagnosis codes (`ICD9CODE`) and procedure codes (`ICD9PROC`).
- **2016 on:** ICD-10-CM diagnosis codes (`ICD10CODE`); procedure codes were discontinued.
- Codes that look comparable may hide large differences. ICD-10-CM has nearly five times as many diagnosis codes as ICD-9-CM and nearly 19 times as many procedure codes, and conditions are grouped and named differently.
- **IPUMS MEPS provides no ICD-9 to ICD-10 crosswalk.** The source cites a Healthcare Cost and Utilization Project case study (opioid-related inpatient stays) to show how the switch can distort tracking of the same condition.

## 3. Events (`E` records)

- IPUMS combines seven AHRQ files into one event record type: office-based provider visits, outpatient visits, emergency room visits, inpatient hospital stays, dental visits, other medical expenses, and home health. The variable `EVENTYPE` tells you which file a record came from. (The source's overview paragraph lists six of these, omitting dental, but its detailed section lists all seven.)
- **One record is** a visit (most types), a stay (inpatient), or a purchase (other medical expenses).
- **Diabetic supplies:** from 1996 to 2004, insulin and diabetic supply purchases appear in both the other medical expenses and prescribed medicines files. From 2005, they appear only in prescribed medicines.

### Home health works differently
- **One record is one month of similar home health services from one provider.** A nurse who visits every day all year produces 12 records. Multiple providers in the same month produce separate records.
- **Reportable providers:** formal paid agencies, paid independent (self-employed) providers, and informal providers who do **not** live in the same household as the sampled person. Care from household members is not reported.

## 4. Prescribed medicines (`M` and `F` records)

- **One fill record is a single acquisition** of a prescribed medication. Both original purchases and refills are included but **cannot be told apart**. Over-the-counter drugs are excluded.
- **Coverage:** only people for whom at least one prescribed medicine purchase or receipt was reported in the year appear. Others have no records.
- **Two record levels:**
  - `M` (medication-round): one prescribed medicine in one round, identified by `MEPSLINKIDM`. **The same drug obtained in a different round gets a different `MEPSLINKIDM`.** For a drug identifier consistent across rounds, use `MEPSDRUGID`.
  - `F` (fill): each fill or refill within a round, identified by `MEPSRXRECID`.
- **Person-level vs. fill-level variables:** summary utilization and expenditure variables exist on the person record (`RXPRMEDSNO`, `RXEXPTOT`, `RXEXPSRC`). Fill records add detail such as the national drug code (`RXNDC`), therapeutic class (`MULTC1`), FDA pregnancy category (`PREGCAT`), and expenditure by payment source (`RXFEXPSRC`).
- **The source's illustration:** one person's tamsulosin records in 2017 show an `M` row followed by its `F` rows, then a new `M` row (with a new ID) for the next round's fills. In the example, fills were bought twice in Round 3, four times in Round 4, and four times in Round 5.

### Changes over time in the prescribed medicines data

| Topic | What changed |
|---|---|
| **Diabetic supplies** | 1996-2017: first reported in the Other Medical Expenses section, then detailed in the prescription section; charge and payment info asked through 2014. From Panel 21 Round 5 and Panel 22 Round 3 (2017): collected only in the prescription section. |
| **Insurance vs. payment-source consistency** | 1999-2018: inconsistencies between household-reported insurance and pharmacy-reported payment sources were edited by moving amounts into "other private" (`RXFEXPOPR`) or "other public" (`RXFEXPOPU`). From 2019: those "other" variables were discontinued and the consistency editing stopped. |
| **2009 edit** | If the third-party payer was public and its amount was missing, pharmacy-reported zero out-of-pocket amounts were kept rather than imputed. |
| **Outlier price rules** | 2007: looser rules (more price variation accepted). 2009: stricter thresholds for fills with partial payment data, looser for complete payment data. 2020: updated process, giving **lower generic drug prices than 2019 and fewer generic fills with third-party payments**. |
| **Medicare/Medicaid** | 2008: editing improvements shifted payment by source (more private insurance spending on Medicare beneficiaries; less out-of-pocket and more Medicaid among Medicaid enrollees). 2009: for people with both Part D and Medicaid, Medicaid and other state or local payments were no longer recoded as Medicare. |
| **Specialty drug prices** | From 2017: higher imputed prices allowed, raising total expenditures for specialty drugs with imputed prices. |

## 5. Linking records

**General rules**
- Use `YEAR` as part of the key whenever you link multiple years. Round 3 records can appear in **both** of a person's calendar years (a condition reported in Round 3 by a Panel 21 member could appear in both the 2016 and 2017 data).
- Condition, event, and medication records link to person and round records through `MEPSID` + `YEAR`.
- IPUMS also keeps the original AHRQ identifiers (`CONDID`, `EVNTID`, and for prescriptions `LINKIDF`, `LINKIDM`, `LINKIDK`, `EVNTIDK`), so you can link to AHRQ's own files for variables IPUMS doesn't yet offer.

### Condition to event (via the `J` link record)
Adding a condition variable to your cart automatically adds the link variables. Keys: `MEPSCONDID` (on `X`), `MEPSEVNTID` (on `E`), `MEPSCONDIDJ` and `MEPSEVNTIDJ` (on `J`).

1. Link conditions to link records (`MEPSCONDID` to `MEPSCONDIDJ`, plus `YEAR`): one-to-many. Every link record matches a condition. Before 2018, not every condition has a link; from 2018, every condition does, because conditions are only kept if tied to an event or prescription.
2. Link events to link records (`MEPSEVNTID` to `MEPSEVNTIDJ`, plus `YEAR`): one-to-many. Every link record with `EVENTYPEJ` other than 8 (prescribed medicines) matches an event. Not every event has a link (for example, a general checkup).
3. Join the two results on `MEPSCLNKID` + `YEAR`: one-to-one, except for `EVENTYPEJ = 8` records.

The result is event-condition pairs; one event can have several conditions and one condition several events. IPUMS provides linking scripts in Stata and R (links on the source page).

### Prescribed medicine to event (via the `K` link record)
- **Availability warning:** AHRQ **discontinued the public-use version of the file behind the `K` records starting in 2021**, judging it of little use for studying prescribers because so few drugs link to them. IPUMS offers the `K` variables for 1996-2020 only; 2021 onward requires restricted-data-center access through AHRQ.
- **Avoid many-to-many merges:** first either summarize fills to the medication-round level or reshape fills from long to wide, because several fills can attach to several events.
- Keys: `MEPSLINKIDF`, `MEPSLINKIDM`, `MEPSLINKIDK`, `MEPSEVNTID`, `MEPSEVNTIDK`, `MEPSRXLKIDK`. The four-step logic mirrors the condition-event process above.

### Prescribed medicine to condition (via the `J` link record)
- Same idea, using `J` records with `EVENTYPEJ = 8`, and the same advice to summarize or reshape fills first.
- Every condition tied to a prescription has a `J` record with `EVENTYPEJ = 8` and at least one matching medication record, but not every prescription is tied to a household-reported condition.

## 6. Analytic guidance from the source

- The prescribed medicines file **alone cannot produce population estimates**, because not everyone appears in it.
- For person-level questions (for example, the share of people with any prescription), aggregate to the person level and use **person-level records as the denominator**. Define the unit of analysis carefully (persons, not fills).

## 7. Additional resources listed by the source

- AHRQ's 2008 publication on understanding and analyzing MEPS-HC medical condition data (PDF hosted by IPUMS).
- AHRQ file documentation: HC-207 (2018 Medical Conditions), HC-154 (2012 Medical Conditions), HC-206G (2018 Office-based Provider Visits), HC-197H (2017 Home Health), HC-094C (2005 Other Medical Expenses).

## Notes for this project

- **This page is only relevant if you use record-level data** (events, conditions, prescriptions). If you stay with annual person-level variables, you can skip it except for the comparability points.
- **Comparability breaks collected here:** the condition definition (2007, 2017/18), ICD-9 to ICD-10 (2016), diabetic supplies (2005, 2017), prescription editing and pricing (2007, 2008, 2009, 2017, 2019, 2020). These add to the breaks in `meps_2018_questionnaire_changes.md` and `meps_2020_covid_changes.md`.
- **Possible double counting of records across years:** because Round 3 records can appear in two calendar years, summing event, condition, or fill counts across years could count some records twice. Always key on `YEAR` and think about whether Round 3 duplicates matter for your design.
- **If you analyze visits as an access measure,** event records would be the source. Use the person-level records as the denominator, per the source's guidance for prescriptions.
- **Not covered by this page:** weights and variance estimation for record-level analyses (see `meps_variance_estimation.md` and verify with AHRQ guidance), and variable-level documentation for individual event types.
