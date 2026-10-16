---
title: Extract Data Structures Available through IPUMS MEPS (notes)
source_url: https://meps.ipums.org/meps/userNotes_extractStructures.shtml
source_publisher: IPUMS MEPS (University of Minnesota)
date_retrieved: 2026-10-10
format: Paraphrased summary, not a verbatim copy. The layout illustrations below are schematic examples I made up, not the source's tables. Consult the source page for its real examples.
---

# IPUMS MEPS Extract Data Structures

When you build an IPUMS MEPS extract you choose a **data structure**, which controls what one row means and which kinds of variables you can include. These notes summarize the four options described in the IPUMS user note linked above. Companion note: `meps_dus_rus_families_persons.md` (identifiers).

## 1. Quick comparison

| Structure | One row is... | Person-level vars | Round-level vars | Condition and event vars | Notes |
|---|---|---|---|---|---|
| **Rectangular on person** (default) | one person in one year | Yes | No | No | Simplest; the default |
| **Rectangular on round** | one person, one round, one year (three rows per person-year) | Yes (repeated on each row) | Yes | No | |
| **Hierarchical** | mixed: person, round, condition, and event records stacked | Yes | Yes | **Yes (only this structure)** | Several record types in one file |
| **Wide on person** | one person in one year, with round-level values spread across columns | Yes | Yes | No | Variable names get suffixes |

"Person-level" variables are the ones listed under the "Annual" menu when selecting data; "round-level" are those under the "Round" menu.

## 2. The four structures in detail

### Rectangular on person (the default)
- One record per person per year.
- Only person-level variables (the "Annual" menu) can be included.

Schematic layout (made-up values):

```
mepsid  panel  year  relyr  age  ...
A       20     2015  1      65
B       20     2015  1      57
```

### Rectangular on round
- One record per round, person, and year. In a given year each person has **three** round-level records.
- Person-level and round-level variables can both be included. Person-level values simply repeat on each of the three rows.

```
mepsid  year  age  roundrd  agerd  ...
A       2015  65   1        64
A       2015  65   2        65
A       2015  65   3        65
```

### Hierarchical
- Can contain person-, round-, condition-, and event-level records. **It is the only structure that allows condition-level and event-level variables.**
- For each person-year there is one person-level record (only person-level variables), then three round-level records (only round-level variables), followed by condition and event records.
- Each record type fills in only its own variables, and the other columns are blank for that row (shown as `.` in the source). A `rectype` column identifies the record type.
- The `rectype` codes are explained on a different IPUMS page (see `meps_conditions_events_prescriptions.md`): `P` person, `R` round, `X` condition, `E` event, `J` condition-event link, `M` medication-round, `F` medication-round fill, `K` event-medication-round link. This extract-structures page itself does not define them. (An earlier draft of this note said the codes were undefined; that was incomplete.)

```
rectype  mepsid  year  age  roundrd  agerd  ...
P        A       2015  65   .        .
R        .       .     .    1        64
R        .       .     .    2        65
R        .       .     .    3        65
E        .       .     .    .        .       (event-level fields filled)
```

Because of this layout, most analysis tools need extra steps to read it (for example, splitting records by type).

### Wide on person
- One record per person per year, but it holds both person- and round-level variables, written across columns.
- **Variable names change.** Person-level variables get a suffix `_1` or `_2` for the first or second year of MEPS data collection (see `RELYR`). Round-level variables get two-part suffixes from `_1_1` through `_2_5`: the first number is the year of data collection (1 or 2), the second is the round (1 to 5). So `_1_1` is year 1, Round 1, and `_2_5` is year 2, Round 5.
- **Observation from the source's example:** each person has two rows, one per calendar year, with the other year's columns blank. For instance, in the 2015 row the `_1` columns are filled and the `_2` columns are empty. It is not one row per person per panel.

```
mepsid  year  age_1  age_2  agerd_1_1  agerd_1_2  agerd_1_3  agerd_2_3  agerd_2_4  agerd_2_5
A       2015  65     .      64         65         65         .          .          .
A       2016  .      66     .          .          .          65         66         66
```

## 3. Observations from the source's examples

- **Person ID format:** in the source's examples, the `mepsid` values begin with the panel number (a panel-20 person's ID starts with 20). That matches the idea that `MEPSID` encodes the panel. Verify against the codebook.
- **Two year concepts:** `year` is the calendar year; `relyr` is the relative year within the person's two-year panel (1 or 2).
- **Event and condition data** in these extracts appear only in the hierarchical structure.

## Notes for this project

- **Which structure is `meps_00003`?** Your exploratory extract's codebook (`.cbk`) should say. Knowing this tells you what one row means before you count anything. If it's the default rectangular-on-person structure, the number of rows per year is the number of person-year records.
- **A validation idea:** if the extract is rectangular on person and covers all years, the number of rows per year can be compared with `n_persons` in `meps_counts_by_year.csv`. A match would tell you which definition of "person" the counts file uses; a mismatch would also be informative (for example, if the counts file includes people the extract excludes, or vice versa). This is a check, not a guarantee, since extracts can be restricted by sample or variable choices.
- **Choosing a structure for the real analysis:**
  - Annual outcomes such as access or insurance by year: rectangular on person is usually enough.
  - Within-year timing across rounds: rectangular on round.
  - Panel-level, two-year longitudinal analysis: wide on person (note the renamed variables and the two-rows-per-person pattern).
  - Anything needing individual events or conditions (visits, diagnoses): hierarchical is the only option.
- **Design variables in hierarchical files (my inference, verify):** `STRATANN` and `PSUANN` are person-level, so they sit on the person records in a hierarchical extract. Analyzing event-level data would require carrying them onto the event rows yourself. See `meps_variance_estimation.md`.
- **Not covered by this page:** the full list of variables available per structure, and file size or performance considerations.
