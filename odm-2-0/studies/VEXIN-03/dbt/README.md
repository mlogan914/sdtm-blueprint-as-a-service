# VEXIN-03 Demographics model

Follow the [repository quick start](../../../../README.md#quick-start) to set up Python, configure the VEXIN_03 profile and generate [dm.sql](models/sdtm/dm.sql). From this directory, run the following command.

```bash
dbt build --select +dm
```

This loads [raw_dm](seeds/raw_dm.csv) and [raw_ds](seeds/raw_ds.csv), builds a DM view in DuckDB, and checks USUBJID for nulls and duplicates. Expect 40 subjects, including five screen failures. The disposition seed contains a duplicate DSDTC_RAW header, so the loader may rename the second column. The planned-arm join uses DSDECOD and subject identifiers.

Use the [sample query](../../../../docs/sample-output.md) to inspect two subjects. For changes to study logic, edit the [DM overrides](../overrides/custom/dm/) and [configuration](../config/), then rerun the generator before building. dbt alone does not regenerate the SQL.

Review [known limitations](../../../../docs/limitations.md), including incomplete derivations and supplemental qualifier handling.
