---
title: Changes to MEPS Missing Data Codes (notes)
source_url: https://meps.ipums.org/meps/userNotes_missingDataCodes.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording.
---

# MEPS Missing Data Codes

Notes on how MEPS and IPUMS MEPS represent missing data, and what changed in 2018, summarized from the IPUMS MEPS user note linked above. Companion note: `meps_2018_questionnaire_changes.md`.

## 1. Two layers of codes

- The **original MEPS public-use files** use negative numeric codes, each meaning a different reason for missingness. The source calls these "MEPS Codes."
- **IPUMS MEPS** maps them onto a smaller set of **labels**. The numeric code IPUMS uses for missing data **varies by variable**, so refer to the labels (and each variable's codebook entry), not to fixed numbers.

## 2. Code mapping table

| Original MEPS code | Meaning | Years used | IPUMS MEPS label |
|---|---|---|---|
| -1 Inapplicable | Not asked because of a skip pattern | 1996 on | Not in universe (NIU) |
| -2 Determined in previous round | Not asked this round because the current main job hadn't changed | 1996 on | Determined in previous round |
| -3 No data in round | Person has no data for the round | 1996 only | Unknown-not ascertained |
| -7 Refused | Asked, and the respondent refused | 1996 on | Unknown-refused |
| -8 DK | Asked, and the respondent didn't know (or the information couldn't be ascertained) | 1996 on | Unknown-don't know |
| -9 Not ascertained | Interviewer did not record the data | 1996-2017 | Unknown-not ascertained |
| -10 Hourly wage at or above a cutoff | Hourly wage top-coded for confidentiality; the cutoff changes each year | 1997 on | See the variable documentation for `WAGEHRRD` and `WAGENEWRD` |
| -13 Initial wage imputed | Wage was imputed earlier, so no updated wage is on this file | 2004 on | Unknown-not ascertained |
| -15 Cannot be computed | Value cannot be derived from the data | 2018 on | Unknown-not ascertained (usually; see section 4) |

## 3. The 2018 change

- When MEPS redesigned its data collection instrument in 2018, code **-9 was retired and -15 introduced**.
- Meanings shifted slightly for two IPUMS labels, "Unknown-don't know" and "Unknown-not ascertained."
- AHRQ's documentation for the 2018 Full Year Consolidated file says that cases that used to be -9 are now split between -8 (DK) and -15 (cannot be computed), with **most going to -8**.
- **Practical effect:** for some variables, the frequency of "Unknown-don't know" is **higher from 2018 onward** than before.
- The source says that unless you are analyzing missingness itself, the change is unlikely to affect your analysis.

### Why "Unknown-not ascertained" was used before 2018

| Reason | Example IPUMS variable |
|---|---|
| Confidentiality | `ARTHGLUPAGE` |
| Skipped question on a pencil-and-paper questionnaire (such as the SAQ) | `ADHECR` |
| Not enough information to build a constructed variable | `MARSTRD` |
| Edited variable differs from the information in the interview software (CAPI) | `HYPERTENEV` |

- **From the 2018 sample on,** "Unknown-not ascertained" keeps those explicit reasons, but all *other* cases where information couldn't be ascertained are coded "Unknown-don't know." That widens the meaning of "Unknown-don't know" beyond people who actually answered "don't know."

## 4. How IPUMS handled -15

- IPUMS staff chose **not to create a new label** for -15.
- **In most cases** -15 maps to "Unknown-not ascertained," the same destination -9 had in earlier years.
- **In rare cases** -15 maps to NIU. This happens only where IPUMS defined a variable's universe by excluding "Not Ascertained" codes, to minimize disruption when analyzing 2018 and earlier years together.

## Notes for this project

- **Always convert missing codes before computing.** In the raw files, the codes are negative numbers; if you compute means or counts without recoding them, they will distort results. In IPUMS extracts, check each variable's codebook entry for its actual missing-value codes, because they differ by variable.
- **Don't compare "don't know" rates across 2018** without care. The label's meaning expanded, so a rise in "Unknown-don't know" after 2018 may reflect the coding change rather than respondent behavior. Collapsing the two unknown labels into one "unknown" category is a simple way to keep the series comparable.
- **Relevance to access and insurance variables:** if you report item nonresponse or missingness for these variables, treat 2018 as a break (consistent with `meps_2018_questionnaire_changes.md`, which first mentioned the code change).
- **Check the NIU rule:** "not in universe" means the question was not asked of that person; it is not the same as missing. Whether to treat it as missing depends on the research question.
- **Not covered by this page:** variable-by-variable lists of which codes apply, and recommendations on imputation or handling methods.
