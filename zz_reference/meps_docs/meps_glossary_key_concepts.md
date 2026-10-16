---
title: Glossary of Key Concepts and Terms, IPUMS MEPS (notes)
source_url: https://meps.ipums.org/meps/glossary_key_concepts_and_terms.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact definitions.
---

# Glossary of Key MEPS Concepts

Definitions of the terms that determine who is in the MEPS data and how people are grouped, summarized from the IPUMS MEPS glossary linked above. Companion notes: `meps_hc_sample_design.md`, `meps_sampling_weights.md`.

## Quick reference

| Term | One-line meaning | IPUMS variables |
|---|---|---|
| Inscope | In the civilian noninstitutionalized U.S. population | `INSCOP`, `INSCOP1231`, `INSCOPEV`, `INSCOPRD` |
| Key | Entered MEPS through a responding NHIS household (or joined one after being out of scope) | `KEYNESS` |
| Eligible | Data collection was to be done for this person | `ELIG1231`, `ELIGRD` |
| Disposition | Reason data collection continued or stopped for a person | `PSTATSRD` |
| SAQ eligible | Adults who qualified for the Self-Administered Questionnaire | `SAQELIG` |
| Reporting unit (RU) | A family-type group in a sampled dwelling, interviewed as one unit | `RULETR`, `RUSIZE`, `RUCLAS`, `RURSLTRD` (plus `...RD` round-level versions) |
| Reference person | The person who owns or rents the dwelling (usually) | `REFPRS`, `REFPRSRD` |

Variables ending in `RD` are round-level versions.

## Inscope

- **Meaning:** sample persons who are part of the civilian noninstitutionalized U.S. population.
- **Partial-year people stay in the data.** People who become institutionalized, join the military, move abroad, or are born or die during the panel remain sample persons and appear in the data files **with positive person weights**.
- **But data reflects only the inscope period.** Nothing was collected for the time they were out of scope, so their annual utilization, expenditure, and insurance variables cover only the part of the year they were inscope.
- **Status is reassessed every round.**
- AHRQ has a report on identifying and handling partially inscope people: https://meps.ahrq.gov/about_meps/hc_sample.shtml
- **Four IPUMS variables, each for a different time frame:**
  - `INSCOP`: status for the portion of Round 5/3 that covers the current year
  - `INSCOP1231`: status on December 31
  - `INSCOPEV`: whether the person was ever inscope during the year
  - `INSCOPRD`: status in the current round (round-level)

## Key

- **Meaning:** a sample person who either belonged to a responding NHIS household at the NHIS interview, or joined a family tied to such a household after being out of scope at that time.
- **Examples of people who may have been out of scope then:** newborns and people returning from military service, an institution, or residence abroad.
- **Variable:** `KEYNESS`.
- **Gotcha:** key status is fixed when a person enters MEPS. A key person might therefore not be part of the civilian noninstitutionalized population at some later point.

## Eligible

- **Meaning:** sample persons who were part of the civilian noninstitutionalized population for at least one day of the year. In practice, it identifies for whom data were to be collected.
- **Who is eligible:**
  - All key, inscope persons in a sampled RU.
  - Non-key persons only if they live in an RU with at least one key, inscope person, and only for as long as they live with such a person.
  - Out-of-scope persons only under the same living-arrangement condition, and per the glossary only military persons fit that description.
- **Variables:** `ELIG1231` (status on December 31), `ELIGRD` (round-level).

## Disposition

- **Meaning:** the reasons data collection for a person continued or ended.
- **Variable:** the round-level `PSTATSRD` can identify people who moved during the reference period, died, were born, were institutionalized, or were in the military.

## SAQ eligible

- **Meaning:** a sample person who (a) was not deceased or institutionalized, (b) did not move out of the U.S. or into a military facility, (c) was not a nonrespondent at the Round 2 or Round 4 interview date, and (d) was 18 or older.
- **Rule:** no RU members added in Round 3 or Round 5 were asked to complete the SAQ.
- **Variable:** `SAQELIG`.

## Reporting unit (RU)

- **Meaning:** a group of people in the sampled dwelling unit who are related by blood, marriage, adoption, foster care, or other family association.
- **Interviewed as one entity.**
- **Student exception:** unmarried college students under 24 who usually live in the sampled household but were away at school at the Round 3/1 interview are treated as a **separate RU** from their parents for data collection.
- **Variables** (each with a round-level `RD` version, except `RURSLTRD`, which is round-level only):
  - `RULETR`: RU letter as of December 31
  - `RUSIZE`: RU size as of December 31
  - `RUCLAS`: RU classification as of December 31
  - `RURSLTRD`: RU result in the current round

## Reference person

- **Meaning:** the person who owns or rents the dwelling unit, usually. For student RUs, the student is the reference person.
- **Variables:** `REFPRS` (as of December 31), `REFPRSRD` (round-level).

## Notes for this project

- **Meaning of "Number of Families" in `meps_counts_by_year.csv` is still open.** It could be counting reporting units or families, and `meps_dus_rus_families_persons.md` shows these are not the same thing: families fold student RUs back in with their parents. (An earlier draft of this note called the RU the most plausible reading; that was premature.) The sample design page calls the unit a "Responding Unit" and this page a "Reporting Unit"; they are very likely the same concept, but confirm in AHRQ documentation. The source of the counts file still needs to be identified before this goes into its metadata.
- **"Number of Persons" could mean several things.** Per this glossary, the data files include sample persons with positive weights even if inscope for only part of the year. So a persons count could be: all sample persons, only key persons, only eligible persons, or only inscope-for-the-full-year persons. They differ, and the metadata should say which.
- **`RUSIZE` could be used to cross-check** the persons-per-family pattern in the counts file (about 2.5 early, about 2.1 recently), if you obtain the data.
- **Student RUs affect RU counts, not family counts.** Students living away are split off as their own RU, but when families are defined they are combined with their parents (see `meps_dus_rus_families_persons.md`). An earlier draft of this note said family counts were inflated; that was wrong.
- **Not covered by this page:** exact definitions of weights beyond what's described in the weights note, and any year-by-year changes to these definitions.
