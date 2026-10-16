# MEPS Documentation Notes

Condensed, paraphrased notes on the Medical Expenditure Panel Survey Household Component (MEPS-HC) and the IPUMS MEPS data, written for this project. Each note names its source URL and retrieval date in its front matter. These are summaries, not copies: **go to the source page for exact wording before quoting or relying on a detail.**

All notes retrieved 2026-10-10 from IPUMS MEPS (https://meps.ipums.org). Several notes are themselves adapted by IPUMS from AHRQ documentation for the 2014 file, so details for other years may differ.

## Where to start

- **Interpreting the counts file** (`../meps_counts_by_year.csv`): `meps_panel_design.md`, then `meps_dus_rus_families_persons.md` and `meps_glossary_key_concepts.md`.
- **Choosing an extract:** `meps_extract_structures.md`.
- **Running an analysis:** `meps_sampling_weights.md`, then `meps_variance_estimation.md`.
- **Comparing across years:** the three notes under "Comparability breaks" below.
- **Writing up:** `meps_citation_terms.md`.

## Notes by topic

### Survey design, weights, and variance

| Note | What it covers |
|---|---|
| `meps_hc_sample_design.md` | Who is in the sample: sampling frame (NHIS households), how MEPS differs from NHIS, oversampling |
| `meps_panel_design.md` | Overlapping two-year panels, the five rounds, relative year, why 1996 has one panel |
| `meps_sampling_weights.md` | Which weight goes with which data, and how the person weight is built |
| `meps_variance_estimation.md` | Strata and PSU variables, pooling rules, subpopulation analysis, R translation (untested) |

### Comparability breaks

| Note | What it covers |
|---|---|
| `meps_2018_questionnaire_changes.md` | 2018 questionnaire redesign: conditions, access to care, insurance, SAQ/PSAQ, identifiers |
| `meps_2020_covid_changes.md` | Pandemic-era panel and weighting changes (2020-2022) |
| `meps_missing_data_codes.md` | Missing-data codes and the 2018 switch from -9 to -15 |

Further breaks (condition definitions, ICD-9 to ICD-10, prescription editing and pricing) are in `meps_conditions_events_prescriptions.md`.

### Units and definitions

| Note | What it covers |
|---|---|
| `meps_glossary_key_concepts.md` | Inscope, key, eligible, disposition, SAQ eligible, reporting unit, reference person |
| `meps_dus_rus_families_persons.md` | How dwelling units, families, reporting units, and persons nest; identifier rules |

### Data structure and records

| Note | What it covers |
|---|---|
| `meps_extract_structures.md` | The four extract layouts (rectangular on person or round, hierarchical, wide) |
| `meps_conditions_events_prescriptions.md` | Record types (X, E, J, M, F, K), definitions over time, how to link records |
| `meps_prescription_medications.md` | How prescription data are collected, matched, edited, and imputed |

### Citing and terms

| Note | What it covers |
|---|---|
| `meps_citation_terms.md` | What must be cited, the AHRQ acknowledgement, version tracking. The full formal citation must be copied from the source page. |

## Known open questions

- **What the counts file's "family" and "person" mean** (families vs. reporting units; all sample persons vs. weighted or key persons). The IPUMS source page for the counts gives no definitions. See `../meps_counts_by_year.meta.md`.
- **Why counts swing in some years** beyond the 1996 one-panel explanation (1997 vs. 1998; 2022-2023).
- **Which weight applies to the Preventive SAQ** (not stated in the sources reviewed).
- **Whether the 2018 and 2020 breaks affect the specific variables used** in the analysis.

## Inconsistencies noticed in the sources

- The 2020 COVID page's figure descriptions disagree about how many rounds the extended panels have (nine vs. seven), and it lists raking variables as five in one place and six in another.
- The conditions/events page lists six event types in its overview and seven in its detailed section (dental is omitted from the overview).

## Pages not yet reviewed

| Page | Why it might matter |
|---|---|
| FAQ | Common pitfalls |
| IPUMS MEPS terms of use | Redistribution rules (not covered by the citation page) |
| Merging IPUMS MEPS to AHRQ MEPS-HC data | Needed for longitudinal weights or AHRQ-only variables |
| Income data in MEPS; CPI adjustment factors | If using income, poverty status, or comparing dollars across years |
| Healthcare expenditures | If expenditures are an outcome |
| Revision History | To document which data version was used |
| AHRQ Full Year Consolidated documentation | Authoritative definitions for the specific years used |

## Conventions

- Notes marked "verify" or "inference" flag claims not stated by the source.
- When a later page contradicted an earlier note, the earlier note was corrected in place and says so.
- Untested code in the notes is labeled as such.
