---
title: Changes in Data Collection, Weighting, and Sample Design Introduced for the COVID Pandemic (notes)
source_url: https://meps.ipums.org/meps/userNotes_MEPS_2020_changes.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
original_basis: AHRQ changes to MEPS sample design and weighting for Full Year 2020 (FY20)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording.
---

# COVID-Era Changes to MEPS (2020 onward)

Notes on how the pandemic changed MEPS data collection, panel design, and weighting, summarized from the IPUMS MEPS user note linked above. Companion notes: `meps_hc_sample_design.md`, `meps_sampling_weights.md`, `meps_2018_questionnaire_changes.md`.

## 1. What happened and why it matters

- The pandemic disrupted MEPS data collection in 2020. Interviewing shifted from face-to-face to **telephone**, and response rates were lower than usual.
- MEPS sample design and weighting depend on two other federal surveys, the **CPS** and the **NHIS**. Both were also disrupted by the shutdown, producing nonresponse bias that affected the quality of the Full Year 2020 (FY20) data.
- AHRQ responded with two changes:
  1. It **temporarily changed the panel design** to use three overlapping panels instead of the usual two.
  2. It **adapted the weighting method** to adjust for underreporting in the NHIS.

## 2. Panel design changes

**Background: the normal structure**
- MEPS is longitudinal: five interview rounds over two years.
- Panels overlap sequentially. In a typical year, two panels are being interviewed at once: one in its second year (Rounds 3, 4, 5) and one in its first year (Rounds 1, 2, 3). Round 3 straddles two calendar years.

**What AHRQ did**
- Because fewer people were expected to enter the survey in 2020 (**Panel 25**), AHRQ **extended Panel 23** for at least another year to boost the number of respondents in FY20.
- Per the source's figure descriptions, the actual design after 2018 looked like this:
  - 2017-2019: two panels per year
  - 2020: three panels
  - 2021: four panels
  - 2022: three panels
- Panels 23 and 24 received extra interview rounds.
- For a fuller treatment of panel design, the source points to its own Panel Design user note: https://meps.ipums.org/meps/userNotes_MEPS_panel_design.shtml

**Source inconsistency to be aware of:** the figure descriptions give different round counts for the extended panels (one says Panels 23 and 24 each have nine rounds in total; another says all panels have five rounds except Panel 23, with seven). The body text refers to Panel 23 Rounds 6 and 7 and Panel 24 Round 7. Check AHRQ's panel documentation before relying on any specific round count.

## 3. Effects on round-level variables

- Round-level variables were built for the traditional layout of three rounds per calendar year. The extra interviews had to be squeezed into it.
- In AHRQ's original 2020 file, variables reserved for **Rounds 3 and 5** also contain information from **Round 7** for Panel 24 households, even though the variable names did not change.
- In the IPUMS version, **`ROUNDRD` runs from 1 to 7** for 2020. Values 5, 6, and 7 are round-level records from Panel 24 respondents' Round 5, 6, and 7 interviews.
- **Longer recall:** the sixth interview round had an unusually long recall period, averaging about **7.5 months**, versus six or fewer months for the usual rounds.
- **Employment status by round** (`EMPSTATRD`), as tabulated in the source: the 2019 table has two relative years of rounds; 2020 adds a third group (Rounds 5, 6, 7). Employed-at-interview counts run roughly 6,100-6,400 per round in 2019, about 3,600-3,700 in 2020's first-year rounds, about 4,300-4,500 in 2020's second-year rounds, and about 3,900-4,100 in the added third group. The smaller 2020 first-year counts reflect the smaller incoming Panel 25.

## 4. Data quality issue

- Panel 23's Round 6 covered events from **January 1, 2020 to the interview date**, about 7.5 months on average and roughly two months longer than the recall period of the typical longer rounds.
- Result: **underreporting of less salient events**, such as dental visits and office-based physician visits.
- AHRQ adjusted the Panel 23 weights to address the potential bias.
- Normally two panels are combined to produce annual estimates. For 2020, **three** had to be combined: Panel 25 (Rounds 1-3), Panel 24 (Rounds 3-5), and Panel 23 (Rounds 6-7).

## 5. How the 2020 person weights were built

1. **Separate weights for Panels 23, 24, and 25.** For each: adjust for nonresponse over time, then rake to **CPS** population estimates on age, sex, education, census region, and MSA status.
2. **Panel 23 starting weights:** people who participated in 2019 and were still present in 2020 got their **2019 full-year weight** as the initial weight. In-scope people who joined in 2020 after being out of scope in 2019 started with the **2019 family weight**.
3. **Panel 23 further steps:** adjust for person-level nonresponse in Rounds 6 and 7, then rake to control totals from the **March 2021 CPS**, which reflects estimated population totals as of **December 31, 2020**.
4. **Education controls were rebuilt.** The pandemic affected CPS estimates of income and education in 2020-2021, so AHRQ used a **regression approach** to derive education control totals for raking.
5. **Panels 24 and 25:** same process, except Panel 25 started from its **2020 Round 1 person weight** rather than the 2019 full-year weight.
6. **Combining panels:** the three panel weights were merged using "effective sample size" factors: **0.29** (Panel 23), **0.36** (Panel 24), **0.35** (Panel 25).
7. **Final raking** of the combined weights on age, sex, race, education, census region, and MSA status.

**Source inconsistency:** the page describes the raking variables as five in the first mention (no race) and six in the last. The six-variable list is the one in step 7. Check AHRQ's weighting documentation for the definitive list.

## Notes for this project

- **Possible link to the counts file.** `meps_counts_by_year.csv` shows unusual swings around 2020-2023. This page documents extra panels in 2020-2022, including a four-panel year (2021), plus lower response rates. That is consistent with some of the pattern, but this page does not report the counts themselves, and it does not explain the 2022-2023 decline. Confirm against AHRQ documentation before writing an explanation into the file's metadata.
- **Treat FY20 as a potential series break,** especially for visit-based or event-based outcomes, since the long Round 6 recall caused underreporting of less salient events.
- **Telephone mode in 2020** may also affect comparability, though the page does not quantify this.
- **Check which IPUMS variables are affected.** `ROUNDRD` has a different range in 2020. Round-level code that assumes values 1-5 may break.
- **Not covered by this page:** 2021 and later data-quality assessments, and how to pool or compare across the 2020 break.
