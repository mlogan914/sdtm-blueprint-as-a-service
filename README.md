# SDTM Blueprint-as-a-Service (BaaS)

BaaS uses the **CDISC Operational Data Model (ODM)** as a blueprint for generating SQL for the Study Data Tabulation Model (SDTM). The goal is to reuse decisions already made during study design so clinical programmers spend less time rebuilding mappings and transformation code across studies and domains.

## Project vision

**BaaS depends on a consistent study definition. The team chooses how to produce it.** A study team can author ODM directly, generate it from a standards library or supply a compatible export. The workflow requires neither an electronic data capture (EDC) platform nor a metadata repository.

The goal is to make ODM the common structure inside BaaS even when the user starts with another format. Today the pipeline reads ODM 2.0 XML. A future generator could prepare that XML from other structured inputs, so every study would use the same matching and SQL generation workflow.

BaaS puts the ODM study definition to work. It pairs ODM items with target definitions from the SDTM Implementation Guide (SDTMIG), proposes mappings and generates the repetitive parts of a dbt SQL model. Programmers review those mappings and supply the clinical rules for joins and derivations.

### What do I need today?

| Input | Role in the demonstration |
| --- | --- |
| ODM 2.0 XML | Describes the source fields. Review the [input conventions](docs/architecture-overview.md#what-the-adapter-reads) before using a new definition. |
| SDTMIG v3.4 JSON | Supplies the target definitions. The demo includes a local copy. |
| Study configuration and SQL | Supply joins and derivations where a direct assignment is insufficient. |
| Clinical records | Populate the model at execution time. The sample CSV files contain records and cannot replace the ODM definition in the current workflow. |

### Why ODM?

Consider one field from the [VEXIN-03 study definition](odm-2-0/studies/VEXIN-03/inputs/odm/VEXIN-03/odm.xml).

```xml
<ItemDef OID="IT.DM.SUBJID" Name="SUBJECT" DataType="text" Length="200" />
```

The raw column is called `SUBJECT`. The study team has already encoded its intended destination, `DM.SUBJID`, in the item identifier. BaaS checks that target against the SDTMIG reference and generates `dm_input.subject AS SUBJID`. The programmer can trace that assignment back to the study definition.

**The naming convention is a study design choice.** ODM gives teams a standard way to carry identifiers. It does not require identifiers to encode SDTM targets. The [matcher](docs/matching_logic.md) depends on that distinction, especially when a vendor assigns opaque identifiers.

Melanie Logan explains the motivation in [*We Had the Blueprint the Whole Time: Why Clinical Data Hasn’t Automated (Yet)*](https://mlogan914.github.io/why-clinical-data-hasnt-automated-yet/).

**Current scope.** The VEXIN-03 example builds one target domain, Demographics (DM). It demonstrates the workflow from metadata to a working database view. Multi-domain generation and comprehensive conformance checks are [planned](docs/roadmap.md).

## How it works

```mermaid
flowchart LR
    ODM["ODM 2.0 study definition"] --> Match["Normalize and match"]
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
