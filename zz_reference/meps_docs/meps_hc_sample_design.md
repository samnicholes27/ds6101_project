---
title: MEPS-HC Sample Design (notes)
source_url: https://meps.ipums.org/meps/userNotes_sampledesign.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
original_basis: AHRQ documentation for the 2014 MEPS Full Year Consolidated File (H-171)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording.
---

# MEPS-HC Sample Design

Notes on the sample design of the Medical Expenditure Panel Survey Household Component (MEPS-HC), summarized from the IPUMS MEPS user note linked above. That note is itself adapted from AHRQ documentation for the 2014 Full Year Consolidated File (H-171), so details for other years may differ.

## 1. Overview

- **What it is:** a nationally representative, longitudinal survey of the U.S. civilian non-institutionalized population.
- **Who runs it:** the Agency for Healthcare Research and Quality (AHRQ).
- **Data collected:** information on both families and individuals.
- **Interview schedule:** five interviews per panel, spread over two years.
- **Sampling frame:** the sample is drawn from households that responded to the previous year's National Health Interview Survey (NHIS, run by NCHS). For most panels, the MEPS sample amounts to roughly three-eighths of the responding NHIS households.
- **Why the NHIS link matters:** it supplies additional information about each household and supports longitudinal analysis.
- **Strata:** sample allocation across domains (strata) usually changes from panel to panel, and the domains themselves may change. Within each domain, MEPS takes a systematic sample of eligible NHIS-responding households.
- **Oversample:** Black and Hispanic households are oversampled (see section 3).

## 2. How the MEPS-HC sample differs from the NHIS sample

**Exclusions after selection**
- Responding Units (RUs) made up of students living in student housing, or made up entirely of military personnel, are removed.
- Reason for the student exclusion: the NHIS samples college students in housing separately from their families, but MEPS identifies them through their parents' RU. Removing them prevents students from having more than one chance of selection.
- Military personnel who do not live with civilians are ineligible.
- Every remaining RU from the selected households is fielded in Round 1.

**Timing mismatch with NHIS**
- MEPS subsampling has to happen soon after NHIS responding households are identified.
- A small share of households first counted as NHIS respondents are later reclassified as NHIS nonrespondents, for NHIS analysis purposes.
- Consequence: some MEPS-HC respondents have no corresponding record in the NHIS data and cannot be linked to it.
- Households that respond to MEPS but not NHIS slightly raise the overall MEPS-HC response rate.

**Movers and new households**
- People in an NHIS household who later move to a new household stay in the sample, and the new household is included.
- Exceptions: new households formed after the NHIS interview consisting only of people who entered the target population after that interview, and previously out-of-scope people who joined an existing household but are unrelated to its residents.
- Because of these exceptions, some people are not covered by MEPS-HC: immigrants, people leaving the military, U.S. citizens returning from abroad, and people leaving institutions.
- The source says these groups are a small proportion of the target population.

**Partial-year scope**
- People who are in scope for only part of the year are a distinct group. AHRQ has a separate report on them: https://meps.ahrq.gov/about_meps/hc_sample.shtml

## 3. Oversampling

- **Purpose:** improve the precision of estimates for particular subgroups.
- **Source of the oversample:** the oversampling in the NHIS carries over into MEPS-HC.
- **NHIS design, 1995-2005:** Hispanic households about 2 to 1; Black households roughly 1.5 to 1.
- **NHIS design from 2006:** Asian households were also oversampled.
- **Newer NHIS design (implemented 2016):** oversampling rates for the three groups had not been reported as of the source's writing.
- **Recent panels:** every household assigned to the Asian, Hispanic, and Black domains was sampled with certainty (all such households were included).
- **Analysis implication:** sample weights correct for the oversampling, so population estimates are not distorted by the overrepresented groups.

## Notes for this project

- **Possible link to the counts file (verify before relying on it):** the source uses "Responding Unit (RU)" as the unit fielded in MEPS-HC. The "family" in `meps_counts_by_year.csv` may correspond to RUs, or to MEPS-defined or CPS-defined families, which are different units (see `meps_dus_rus_families_persons.md`). Confirm against AHRQ documentation before recording it in that file's metadata.
- **Panel overlap (confirmed by the IPUMS Panel Design note; see `meps_panel_design.md`):** each panel is followed for two calendar years, so every year after 1996 contains two panels. 1996 had only one, which explains part of its low count in `meps_counts_by_year.csv`. This page does not discuss panels directly.
- **Not covered by this page:** weighting methodology, response rates by year, and changes to the design after 2014. Look elsewhere in the AHRQ documentation for those.
