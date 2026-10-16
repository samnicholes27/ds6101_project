---
title: MEPS Panel Design (notes)
source_url: https://meps.ipums.org/meps/userNotes_MEPS_panel_design.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. The schematic below is my own illustration of the page's example figure. Consult the source page for the original figure.
---

# MEPS Panel Design

Notes on how MEPS panels enter, progress through, and exit the survey, summarized from the IPUMS MEPS user note linked above. Several other notes in this set depend on it: `meps_hc_sample_design.md`, `meps_2020_covid_changes.md`, `meps_dus_rus_families_persons.md`, `meps_extract_structures.md`.

## 1. The basic structure

- Participants enter MEPS as members of a **panel**. Panel 1 entered in 1996, Panel 2 in 1997, and so on, one new panel per year.
- Each panel stays in the survey for **two calendar years**.
- Each panel is interviewed **five times** ("Rounds" 1 through 5) over those two years.
- All households get all five interviews unless they leave the survey.

## 2. How panels overlap (schematic)

```
Calendar year:   1996    1997    1998    1999
Panel 1:         year 1  year 2
Panel 2:                 year 1  year 2
Panel 3:                         year 1  year 2
```

- In any calendar year, **two panels** are in the survey: one in its first year (entering) and one in its second year (finishing).
- **The exception is 1996.** As the first year of the whole survey, it has only **one panel**. Every other year has two.
- "Relative year" (variable `RELYR`) refers to the panel's first or second year in the survey (1 or 2), as opposed to the calendar year.

## 3. Rounds and reference periods

| Round | Which year of the panel | Interview timing | Reference period (the time respondents report on) |
|---|---|---|---|
| 1 and 2 | First year (relative year 1) | Always in the first survey year | Also in the first survey year |
| 3 | Second year | Typically in the second survey year | **May fall in the first year, the second year, or span both** |
| 4 and 5 | Second year (relative year 2) | Always in the second survey year | Also in the second survey year |

- The interviews are **retrospective**, so someone can be alive for part of the Round 1 reference period but die before the Round 1 interview.
- **Round 3 is the hinge:** because its reference period can straddle two calendar years, its records can show up in both years of a person's data. This matches what the extract-structures and conditions/events notes say about Round 3 records appearing in two years.
- **A possible confusion:** the 2020 COVID note describes the first-year panel as contributing Rounds 1-3 and the second-year panel Rounds 3-5 to a calendar year's data. That is about which round records go into each year's data, while this page describes when interviews happen. The two are consistent if Round 3 data is attributed to both years because of its reference period.

## What this explains, and what it doesn't

**Explained by the page**
- **1996 is low by design.** `meps_counts_by_year.csv` shows 8,655 families and 21,571 persons in 1996, compared with 13,087 and 32,636 in 1997. In 1996 only one panel was in the survey; in 1997 a second panel had entered.
- **Why every year's data mixes two cohorts.** Each year's data includes people in their first year and people in their second year.

**Not explained by the page**
- Why 1997 is high and 1998 low (13,087 vs. 9,023 families), or why counts fall in 2022-2023. The page says nothing about panel sizes, response rates, or sample changes. (The COVID note covers 2020-2022 panel changes, but not the 2022-2023 decline.)

## Notes for this project

- **Do not sum yearly counts as distinct units.** Because each panel is in the survey for two calendar years, the same families and persons appear in two consecutive years' data. A total across years would count many of them twice. The page does not discuss the counts file directly, so that this applies to its columns is an inference from the design.
- **Interpreting a year's count:** it combines newcomers (first-year panel) and continuers (second-year panel), so changes from year to year can reflect panel size differences rather than population change.
- **Pooling years in analysis:** this is why the weighting and variance notes insist on pooled weights and pooled strata/PSU variables (`meps_variance_estimation.md`): two panels contribute to every year, and the same panel contributes to two years.
- **Round 3 handling:** if you work with round- or event-level data, decide how to treat Round 3 records that appear in both years (see `meps_conditions_events_prescriptions.md`).
- **Not covered by this page:** panel sizes by year, the number of respondents lost to attrition, and any panel design changes after the early years (the 2020 COVID note covers the pandemic period).
