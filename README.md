# SDTM Blueprint-as-a-Service (BaaS)

BaaS explores how clinical programming teams can reuse study metadata to generate reviewable SQL for the Study Data Tabulation Model (SDTM). The goal is to reduce repeated mapping and programming work **across studies and SDTM domains** while keeping clinical decisions in the hands of the study team.

**Current scope.** The VEXIN-03 example builds one target domain, Demographics (DM). It demonstrates the workflow from metadata to a working database view. Multi-domain generation and comprehensive conformance checks are [planned](docs/roadmap.md).

## Project vision

Study teams already describe the fields they collect. The SDTM Implementation Guide (SDTMIG) describes the variables they need to produce. How much of the work between those two descriptions can teams reuse?

BaaS uses the metadata to propose mappings and write the repetitive parts of a dbt SQL model. Programmers review the proposals, supply study-specific joins and derivations, and inspect the generated SQL. For example, the same workflow could help a team build a subject-level domain and an event-level domain. Each would still need its own rules for what counts as one record and how to check it.

## How it works

```mermaid
flowchart LR
    ODM["Study metadata (ODM XML)"] --> Match["Normalize and match"]
    IG["SDTMIG JSON"] --> Match
    Match --> CSV["Candidate mappings"]
    CSV --> Generate["Generate SQL"]
    Rules["Study rules and SQL"] --> Generate
    Generate --> Model["dbt model"]
    Model --> Build["Build and test"]
    Data["Study data"] --> Build
    Build --> View["Domain view"]
```

| Stage | What BaaS does | What the study team checks |
| --- | --- | --- |
| [Match](docs/matching_logic.md) | Compares CDISC ODM 2.0 item identifiers with bundled SDTMIG v3.4 definitions. | Do the identifiers encode meaningful targets? Are the source values compatible? |
| [Generate](docs/scaffold_generation_logic.md) | Combines direct assignments, configured SQL and placeholders for unresolved fields. | Which joins or derivations need study-specific logic? |
| [Build and review](docs/sample-output.md) | Runs the model in DuckDB through dbt. | Does each row represent the intended observation? Are required values present and correct? |

See the [architecture](docs/architecture-overview.md) and [design principles](docs/design-principles.md) for the reasoning behind this division of work.

## What the example demonstrates

VEXIN-03 uses demographics and disposition records to build **one DM view**. A direct assignment supplies `SEX`, a custom derivation combines race checkboxes, and a join supplies planned treatment arms. The disposition records are inputs. The example does not generate a Disposition (DS) domain.

When a field requires a derivation, the programmer can supply reusable standard SQL or custom SQL for the study. In VEXIN-03, the generator writes `NULL` placeholders for `AGE` and `RFSTDTC` because it has no executable derivation for either field. See [how to supply a derivation](docs/scaffold_generation_logic.md#changing-a-derivation).

The dbt tests check that subject identifiers are present and unique. See [known limitations](docs/limitations.md) and [CI coverage](docs/ci_cd_roadmap.md) before interpreting a passing build.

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

**Expected result**

The build produces 40 DM rows for 40 subjects. Both `USUBJID` checks pass. Planned arms are populated for 35 randomized subjects, and five screen failures have `ARMNRS = SCREEN FAILURE`. See the [sample DM output](docs/sample-output.md) for two example rows and the query to reproduce them.

### Run each step manually

The combined script proceeds without pausing. To review the mapping CSV before SQL generation, follow the [step-by-step study guide](odm-2-0/studies/VEXIN-03/dbt/README.md#run-each-step-manually).

## Explore the repository

- [Shared adapter](odm-2-0/adapters/odm_json/) contains the metadata extractors, matcher and SQL generator.
- [VEXIN-03 study](odm-2-0/studies/VEXIN-03/) contains the sample inputs, configuration, SQL overrides and dbt project.
- [Roadmap](docs/roadmap.md) describes the work needed to support additional domains.

## Author and maintainer

[Melanie Logan](https://github.com/mlogan914) is the creator and principal developer of BaaS. Technical questions and research proposals are welcome. See [how to propose a collaboration](COLLABORATION.md) before starting joint development.

## Citation and attribution

If BaaS informs a publication, presentation, or technical design, please cite the project and include the commit or release you used. Citation metadata is available in [CITATION.cff](CITATION.cff).

> Logan, M. (2025–present). [*SDTM Blueprint-as-a-Service (BaaS)*](https://github.com/mlogan914/sdtm-blueprint-as-a-service). GitHub.

## Copyright and reuse

Copyright © 2025–2026 Melanie Logan. All rights reserved. This repository is public for review and discussion. Contact [Melanie Logan](https://github.com/mlogan914) for permission to reuse the code or documentation, including in commercial products. See the [usage terms](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md).
