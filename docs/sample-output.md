# VEXIN-03 sample DM output

These two rows come from the DM view built by the [quick start](../README.md#quick-start).

| `SUBJID` | `ARMCD` | `ARM` | `ARMNRS` |
| --- | --- | --- | --- |
| `2003` | `VEXIN-50mg` | `Pelvovexinol-50mg` | `NULL` |
| `3003` | `NULL` | `NULL` | `SCREEN FAILURE` |

Subject `2003` gets its planned arm from the Randomized disposition record. Subject `3003` stays in DM with null planned-arm fields and a reason recorded in `ARMNRS`.

To reproduce the example, run this query against `dev.duckdb` after building DM.

```sql
SELECT SUBJID, ARMCD, ARM, ARMNRS
FROM dm
WHERE SUBJID IN ('2003', '3003')
ORDER BY SUBJID;
```
