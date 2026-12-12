# VEXIN-03 Demographics model

Follow the [repository quick start](../../../../README.md#quick-start) to set up Python, configure the VEXIN_03 profile and generate [dm.sql](models/sdtm/dm.sql). From this directory, run the following command.

```bash
dbt build --select +dm
```

This loads [raw_dm](seeds/raw_dm.csv) and [raw_ds](seeds/raw_ds.csv), builds a DM view in DuckDB, and checks USUBJID for nulls and duplicates. Expect 40 subjects, including five screen failures. The disposition seed contains a duplicate DSDTC_RAW header, so the loader may rename the second column. The planned-arm join uses DSDECOD and subject identifiers.

Use the [sample query](../../../../docs/sample-output.md) to inspect two subjects. For changes to study logic, edit the [DM overrides](../overrides/custom/dm/) and [configuration](../config/), then rerun the generator before building. dbt alone does not regenerate the SQL.

Review [known limitations](../../../../docs/limitations.md), including incomplete derivations and supplemental qualifier handling.

## Run each step manually

Use the same Python environment and dbt profile as the [quick start](../../../../README.md#quick-start). In place of the combined run above, start from the repository root and run these commands in order.

```bash
cd odm-2-0
export PYTHONPATH=.
```

**1. Convert ODM XML to metadata JSON**

```bash
python3 -m adapters.odm_json.extractors.convert_odm_xml_to_json \
  --study VEXIN-03 --env dev
```

**2. Normalize the bundled SDTMIG JSON**

```bash
python3 -m adapters.odm_json.extractors.normalize_sdtmig_json \
  --study VEXIN-03 --env dev
```

**3. Match ODM items to SDTM variables**

```bash
python3 -m adapters.odm_json.matchers.match_odm_to_sdtm \
  --study VEXIN-03 --env dev
```

This writes `studies/VEXIN-03/runs/metadata/odm_to_sdtm_mapping.csv`.

Review the candidate mappings and study overrides before continuing. The generator reads the CSV as written. It does not require reviewer approval.

**4. Generate the DM dbt model**

```bash
python3 -m adapters.odm_json.scaffolds.scaffold_sql \
  --study VEXIN-03 --env dev --domain DM
```

This writes `studies/VEXIN-03/dbt/models/sdtm/dm.sql`.

**5. Load the seeds, run DM, and test it**

```bash
cd studies/VEXIN-03/dbt
dbt seed --select raw_dm raw_ds
dbt run --select dm
dbt test --select dm
```
