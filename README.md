# SDTM Blueprint-as-a-Service (BaaS)

BaaS turns clinical study metadata into inspectable dbt SQL scaffolds for the Study Data Tabulation Model (SDTM). It compares a study’s case report form metadata from CDISC ODM 2.0 with the SDTM Implementation Guide (SDTMIG). Clinical data programmers can review the resulting mapping CSV and supply study-specific SQL for joins and derivations.

BaaS is under active development. The bundled VEXIN-03 study demonstrates the workflow for Demographics (DM).

## Copyright and collaboration

Copyright © 2025–2026 Melanie Logan. All rights reserved. This repository is public for review and discussion. For permission to reuse the code or documentation, including in commercial products, or to propose a collaboration, contact [Melanie Logan](https://github.com/mlogan914). See the [usage terms](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md).

## Quick start

The VEXIN-03 demo uses Python 3.10 and the pinned dependencies in `odm-2-0/requirements.txt`.

```bash
git clone https://github.com/mlogan914/sdtm-blueprint-as-a-service.git
cd sdtm-blueprint-as-a-service
python3.10 -m venv .venv
source .venv/bin/activate
python -m pip install -r odm-2-0/requirements.txt
```

Add this profile to `~/.dbt/profiles.yml`. dbt creates the DuckDB database when it runs.

```yaml
VEXIN_03:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: dev.duckdb
      threads: 1
```

Generate the model, then load its seeds, build the DM view, and run its tests.

```bash
cd odm-2-0
./bin/run_baas.sh VEXIN-03
cd studies/VEXIN-03/dbt
dbt build --select +dm
```

**Expected result:** The build produces 40 DM rows for 40 subjects. Both `USUBJID` checks pass. Planned arms are populated for 35 randomized subjects, and five screen failures have `ARMNRS = SCREEN FAILURE`. See the [sample DM output](docs/sample-output.md) for two example rows and the query to reproduce them.

### Run each step manually

Use the same Python environment and dbt profile as the quick start. In place of the combined run above, start from the repository root and run these commands in order.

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

## How it works

```mermaid
flowchart LR
    ODM["Study ODM XML"] --> Match["Normalize and match metadata"]
    SDTMIG["Bundled SDTMIG v3.4 JSON"] --> Match
    Match --> CSV["Mapping CSV"]
    CSV --> Generate["Generate dbt SQL"]
    Overrides["Study SQL overrides"] --> Generate
    Generate --> Build["Build with dbt"]
    Data["Sample study data"] --> Build
    Build --> DM["DM view in DuckDB"]
```

1. **Review the mapping.** The [mapping CSV](odm-2-0/studies/VEXIN-03/runs/metadata/odm_to_sdtm_mapping.csv) shows which fields map directly, which need derivations, and where mappings are missing. The matcher uses ODM item identifiers to infer the target and item names to identify raw columns. It also records candidates for supplemental qualifiers.
2. **Supply study-specific SQL.** The generator uses the mapping to build the model and adds the study’s preprocessing and derivation SQL. For example, [DM preprocessing](odm-2-0/studies/VEXIN-03/overrides/custom/dm/prep/prep_input.sql) brings in planned arms from Randomized disposition records. Fields that still need logic can appear as null placeholders.
3. **Build the model.** dbt runs the [generated DM SQL](odm-2-0/studies/VEXIN-03/dbt/models/sdtm/dm.sql) against the study data in DuckDB.

## Where to look

- [Shared platform](odm-2-0/adapters/odm_json/) contains the metadata extractors, matcher, and SQL generator.
- [VEXIN-03 study](odm-2-0/studies/VEXIN-03/) contains the sample inputs, configuration, SQL overrides, and dbt project.
- [Architecture overview](docs/architecture-overview.md), [matching logic](docs/matching_logic.md), and [scaffold generation](docs/scaffold_generation_logic.md) explain the design in more detail.

## Current scope and roadmap

The VEXIN-03 demo generates and builds DM in DuckDB. Its dbt tests check subject identifiers. Some variables, including `RFSTDTC` and `AGE`, remain null pending exposure and derivation work.

Planned work includes domain filtering for multi-domain generation, supplemental and nonstandard variable outputs, broader SDTM conformance checks, and additional warehouse targets, and CLI packaging. See the [project roadmap](docs/roadmap.md) for the full milestone checklist and the [CI/CD roadmap](docs/ci_cd_roadmap.md) for integration and release plans.
