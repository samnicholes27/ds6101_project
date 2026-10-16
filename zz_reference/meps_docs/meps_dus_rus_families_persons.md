---
title: How Dwelling Units, Families, Reporting Units, and Persons Relate in MEPS (notes)
source_url: https://meps.ipums.org/meps/userNotes_DUs_RUs_families.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. Consult the source page for exact wording.
---

# Dwelling Units, Reporting Units, Families, and Persons

Notes on the four units MEPS uses and how they nest, summarized from the IPUMS MEPS user note linked above. The source assumes you already know the overlapping-panel design (it links its own Panel Design note: https://meps.ipums.org/meps/userNotes_MEPS_panel_design.shtml). Companion notes: `meps_glossary_key_concepts.md`, `meps_hc_sample_design.md`.

## 1. How the units fit together

- Dwelling units (DUs) are selected from primary sampling units. A DU contains one or more **families**, and families are divided into **reporting units (RUs)**. Persons belong to both an RU and a family.
- **Families and RUs differ in one respect only:** student RUs are folded into their parents' unit when families are defined. So one family can span several RUs, but an RU never spans several families.
- Not everyone in an RU answers for themselves. One person is the RU **respondent** and reports for the whole RU.

## 2. Quick reference: identifiers and uniqueness

| Unit | IPUMS variables | Unique within | To identify within a panel | To identify across panels |
|---|---|---|---|---|
| Dwelling unit | `DUID`, `DUIDRD` | a panel | `DUID` | `DUID` + `PANEL` |
| Reporting unit | `RULETR`, `RULETRRD` | a DU | `RULETR` + `DUID` | `RULETR` + `DUID` + `PANEL` |
| Family | `FAMIDYR`, `FAMIDRD` (MEPS definition); `CPSFAMID` (CPS definition) | a DU | family ID + `DUID` | family ID + `DUID` + `PANEL` |
| Person | `PID`, `PIDRD`; `MEPSID`, `MEPSIDRD` | a DU (`PID`) | `PID` + `DUID` | `MEPSID` (IPUMS-built from `DUID` + `PID` + `PANEL`) |

The `RD` versions are round-level.

**Practical rule:** when pooling or linking across years, never use `DUID`, `RULETR`, family IDs, or `PID` alone. Always combine with `PANEL`, or use `MEPSID` for persons.

## 3. The units in detail

### Dwelling unit (DU)
- The physical structure that is part of a primary sampling unit for NHIS sampling purposes.
- Generally consistent with the NHIS definition: occupied housing units. These exclude long-term care institutions (nursing homes, hospitals for the chronically ill or disabled, wards for abused or neglected children) and correctional facilities (prisons, jails, juvenile detention, halfway houses).
- Housing units occupied by active-duty military are excluded too, unless another family member is an eligible civilian (for example, a child whose parents are both on active duty).

### Reporting unit (RU)
- A person or group in the sampled DU related by blood, marriage, adoption, or other family association.
- It is **a unit of survey administration, not an analytic unit.** Each RU is interviewed as one entity.
- All members share the same RU letter. Students living away from home are treated as their own RU.
- Because RUs are not meant for analysis, use the family definitions below when studying families.

### Family
Two types exist:

| | MEPS-defined family | CPS-defined family |
|---|---|---|
| Who counts | People related by blood, marriage, or adoption, or who otherwise **self-identify as a single family unit** | Narrower: **excludes** unmarried partners and in-laws |
| Cohabiting partners | Included | Excluded |
| Foster children | Included until 2017, per the source | Not discussed |
| Main use | Studying outcomes of people who identify as a family unit (`FAMIDYR`) | Poverty classification under federal standards (`POVCAT`, `POVLEV`, `POVCATCPS`); replicating family-level estimates from other sources (`CPSFAMID`) |

### Person
- Every member of a DU is a person with a person number (`PID`) that is unique within the DU.
- The **RU respondent** answers the main questionnaire for all RU members. Other questionnaires (Diabetes Care Survey, SAQ) are completed by the RU member they apply to.
- Related variables: `RESP` (first respondent indicator as of December 31), `REFPRS` (reference person as of December 31).

## 4. Worked example from the source

DUID 12615, from the 2017 data (HC-201): one DU, two families, four RUs, five persons.

- **Family A (four people):**
  - Person 101: 53-year-old woman, head of household, married to person 102, RU A respondent.
  - Person 102: 50-year-old man, member of RU A, not the respondent. Person 101 answers for him.
  - Person 103: 19-year-old daughter, a student, so she forms her own RU (C) and is its respondent.
  - Person 104: 19-year-old son, a student, so he forms his own RU (D) and is its respondent.
- **Family B (one person):**
  - Person 105: 23-year-old woman, head of household, sole member of RU B and its respondent.

The example shows the RU/family distinction: Family A contains three RUs (A, C, D), because the two students are split off as RUs but folded back into their parents' family.

## Notes for this project

- **This resolves part of the counts-file ambiguity, but not all of it.** "Number of Families" could be MEPS-defined families, CPS-defined families, or RUs. These give different numbers. In the source's example, one DU with five people has 2 families but 4 RUs. For a survey-wide count, RUs would exceed families. The metadata for `meps_counts_by_year.csv` should name which unit it counts.
- **Persons per family:** the counts file's drift from about 2.5 to about 2.1 persons per family could reflect real household change, sample composition changes, or definition changes. One definitional candidate is the MEPS family treatment of foster children, which the source says were included only until 2017. The page does not say whether this affects the counts. Treat it as a lead.
- **Double counting across years:** the IPUMS Panel Design note (`meps_panel_design.md`) confirms each panel is followed for two calendar years, so the same families and persons can show up in consecutive years' files. A multi-year total of the counts would then count the same units more than once. (That this applies to the counts file specifically is still an inference.)
- **Pooling code:** use `MEPSID` or `DUID` + `PID` + `PANEL` for persons, and add `PANEL` for any family-level linking.
- **Not covered by this page:** how family counts are computed in AHRQ's published tables, and how definitions changed across years other than 2017.
