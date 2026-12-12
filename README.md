# SDTM Blueprint-as-a-Service (BaaS)

BaaS turns clinical study metadata into inspectable dbt SQL scaffolds for the Study Data Tabulation Model (SDTM). It compares a study’s case report form metadata from CDISC ODM 2.0 with the SDTM Implementation Guide (SDTMIG). Clinical data programmers can review the resulting mapping CSV and supply study-specific SQL for joins and derivations.

## Project vision

Melanie Logan created BaaS to explore a practical question. When a study already describes its source fields and SDTM defines the target variables, how much mapping and programming work can clinical teams avoid repeating?

The VEXIN-03 example shows where automation helps and where clinical judgment matters. The framework can generate a direct assignment for `SEX`, while a programmer supplies the study-specific logic for `RACE`. Reviewers can inspect both the mapping and the resulting SQL.

## Project status

| Capability | Status |
| --- | --- |
| ODM XML ingestion and SDTMIG JSON normalization | Implemented |
| Metadata matching and mapping classification | Implemented |
| SQL scaffolding and study-specific overrides | Implemented |
| dbt execution in DuckDB | Demonstrated for Demographics (DM) in VEXIN-03 |
| Multi-domain generation and broader conformance checks | Planned |

The demo tests subject identifiers. Some variables, including `RFSTDTC` and `AGE`, remain null pending exposure and derivation work. See the [project roadmap](docs/roadmap.md) and [CI/CD roadmap](docs/ci_cd_roadmap.md).

### Regulatory disclaimer

BaaS is an experimental reference implementation for research and evaluation. It has not been validated for GxP production use or regulatory submission. Review and test generated outputs and validate the workflow for its intended use before relying on it in a regulated environment. References to CDISC standards do not imply affiliation, endorsement, or certification.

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

- [Design principles](docs/design-principles.md) explain which decisions stay with the study team.
- [Known limitations](docs/limitations.md) cover mapping assumptions, incomplete derivations and domain selection.
- [Study build guide](odm-2-0/studies/VEXIN-03/dbt/README.md) and [sample output](docs/sample-output.md) show how to check the results.
- [Shared platform](odm-2-0/adapters/odm_json/) contains the metadata extractors, matcher, and SQL generator.
- [VEXIN-03 study](odm-2-0/studies/VEXIN-03/) contains the sample inputs, configuration, SQL overrides, and dbt project.
- [Architecture overview](docs/architecture-overview.md), [matching logic](docs/matching_logic.md), and [scaffold generation](docs/scaffold_generation_logic.md) explain the design in more detail.

## Author and maintainer

[Melanie Logan](https://github.com/mlogan914) is the creator and principal developer of BaaS. Technical questions and research proposals are welcome. See [how to propose a collaboration](COLLABORATION.md) before starting joint development.

## Citation and attribution

If BaaS informs a publication, presentation, or technical design, please cite the project and include the commit or release you used. Citation metadata is available in [CITATION.cff](CITATION.cff).

> Logan, M. (2025–present). [*SDTM Blueprint-as-a-Service (BaaS)*](https://github.com/mlogan914/sdtm-blueprint-as-a-service). GitHub.

## Copyright and reuse

Copyright © 2025–2026 Melanie Logan. All rights reserved. This repository is public for review and discussion. Contact [Melanie Logan](https://github.com/mlogan914) for permission to reuse the code or documentation, including in commercial products. See the [usage terms](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md).
