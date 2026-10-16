---
title: Number of Families and Persons in MEPS-HC Each Year
data_file: meps_counts_by_year.csv
description: Annual counts of families and persons in the Medical Expenditure Panel Survey Household Component (MEPS-HC).
coverage:
  years: 1996-2024
  frequency: annual
  rows: 29
  missing_years: none
source: IPUMS MEPS user note "Number of Families and Persons in MEPS-HC Each Year" (https://meps.ipums.org/meps/userNotes_size.shtml). The title and values match this page; confirm this is where you downloaded it.
date_obtained: TODO - YYYY-MM-DD
created_by: Sam
version: 1.0
last_updated: 2026-10-10
---

# About this file

Counts of families and persons in MEPS-HC for each survey year, 1996-2024.

## Columns

| Column | Type | Meaning |
|---|---|---|
| `year` | integer | MEPS survey year |
| `n_families` | integer | Number of families. TODO: state exactly how a "family" is defined (MEPS family unit vs. household). |
| `n_persons` | integer | Number of persons. TODO: all sampled persons, or only those with a positive survey weight / in scope for the full year? |

No missing values. No special codes.

## Definitions and things to confirm

- TODO: Are these **unweighted sample counts** (people actually in the survey) or weighted population estimates? The magnitudes suggest sample counts, but confirm. The IPUMS source page presents the table with no definitions, notes, or footnotes, so confirm from AHRQ documentation or by comparing with row counts from an IPUMS extract (see `meps_extract_structures.md`).
- Persons very likely **include** the people who make up the families, so the two columns are not additive.
- Persons per family declines from about 2.5 (late 1990s) to about 2.1 (2021-2024).
- 1996 is lower partly by design: as the first survey year it had only one panel, while every later year includes two (IPUMS MEPS Panel Design note). The jump from 1996 to 1997 reflects a second panel entering.
- Each year's count combines two panels (one in its first survey year, one in its second), and each panel appears in two consecutive years. The same families and persons are therefore present in adjacent years, so **do not sum the columns across years as counts of distinct units**. (Inferred from the panel design; confirm with AHRQ documentation.)
- Other swings (for example 1997 vs. 1998, and the drop in 2022-2023) are not explained by the sources reviewed so far. TODO: confirm and record reasons (panel sample sizes, response rates, the 2020-2022 pandemic-era panel changes).

## Processing notes

- Original file had a title line above the header, two trailing blank lines, and a BOM; all removed.
- Column names changed to code-friendly names (`year`, `n_families`, `n_persons`).
- No values were altered.

## Caveats and restrictions

- Citing: publications and research reports using IPUMS MEPS data must cite it and should also acknowledge AHRQ as the source of the underlying MEPS data. See `meps_docs/meps_citation_terms.md`; copy the exact current citation from https://meps.ipums.org/meps/citation.shtml.
- TODO: sharing and redistribution terms for this table. The citation page does not state them; check the IPUMS MEPS terms of use and AHRQ's copyright and usage page.

## Related documentation

Background notes on the survey are in `meps_docs/` (see its `README.md`). Most relevant to this file: `meps_panel_design.md`, `meps_dus_rus_families_persons.md`, `meps_glossary_key_concepts.md`, `meps_hc_sample_design.md`.
