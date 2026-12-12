# VEXIN-03 sample DM output

After the [quick start](../README.md#quick-start), open the study's `dev.duckdb` and run this query.

```sql
SELECT SUBJID, SEX, RACE, ARMCD, ARM, ARMNRS, AGE
FROM dm
WHERE SUBJID IN ('2003', '3003')
ORDER BY SUBJID;
```

| SUBJID | SEX | RACE | ARMCD | ARM | ARMNRS | AGE |
| --- | --- | --- | --- | --- | --- | --- |
| 2003 | M | WHITE | VEXIN-50mg | Pelvovexinol-50mg | NULL | NULL |
| 3003 | F | MULTIPLE | NULL | NULL | SCREEN FAILURE | NULL |

## Four ways a field reaches DM

1. **Direct assignment.** The [mapping CSV](../odm-2-0/studies/VEXIN-03/runs/metadata/odm_to_sdtm_mapping.csv) maps `IT.DM.SEX` directly. The expression `dm_input.sex AS SEX` preserves M and F from the [DM seed](../odm-2-0/studies/VEXIN-03/dbt/seeds/raw_dm.csv).
2. **Study derivation.** Subject 2003 has one race checkbox selected. Subject 3003 has several. The [RACE expression](../odm-2-0/studies/VEXIN-03/overrides/custom/dm/derive_race.sql) produces WHITE and MULTIPLE.
3. **Preprocessing.** The [disposition join](../odm-2-0/studies/VEXIN-03/overrides/custom/dm/prep/prep_input.sql) supplies the planned arm for randomized subject 2003. Subject 3003 has a screen failure record and remains in DM with a reason in ARMNRS.
4. **Derivation placeholder.** The standard AGE derivation is listed in configuration, but the generator cannot find its SQL file. It emits `NULL AS AGE` for every row.

Compare the two meanings of null here. Subject 3003 has a documented reason for the missing planned arm. The empty AGE column tells us about the [derivation setup](scaffold_generation_logic.md#why-age-and-rfstdtc-are-null-in-vexin-03). It tells us nothing about whether age was collected.
