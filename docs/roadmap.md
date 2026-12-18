# Project roadmap

BaaS aims to reduce repetitive SDTM programming while keeping mapping decisions and study-specific derivations visible to reviewers.

## Demonstrated in VEXIN-03

The [sample study](../README.md#quick-start) takes ODM metadata through mapping and SQL generation to a Demographics (DM) view in DuckDB. Programmers can review the mapping and supply study-specific logic. The example shows how the generator preserves target columns as placeholders until the programmer supplies the required standard or custom SQL.

## Phase 1 | Define and test the ODM input conventions

Document which ODM fields the matcher uses, what each field should contain and which conditions need human review. Check schema validity and mapping readiness separately. Exercise the same conventions on domains with different record structures.

### Expanding beyond DM

The first goal is to generate each requested domain independently, even when the mapping file contains several domains. Each output should contain only its own variables. The next step is to verify that a single run can build more than one model with the right record structure and tests for each.

For example, a repeated measurement can produce several rows for one subject. A test that checks only for unique subjects would be inappropriate there.

## Planned work

| Area | Goal |
| --- | --- |
| Domain coverage | Generate multiple SDTM domains in one run and support supplemental qualifiers and nonstandard variables. |
| Mapping quality | Flag gaps in metadata and transformation logic before building datasets. |
| Output validation | Expand SDTM conformance checks beyond the demo's subject identifier tests. |
| Portability | Support additional data warehouses and package the workflow for command-line use. |

## Phase 2 | Generate ODM from other inputs

Explore an optional generator for teams starting with structured files or existing metadata repositories. A generated definition should pass the same checks and produce equivalent mappings for equivalent inputs. Where meaning is ambiguous, the team would supply or confirm the missing information.

## Longer-term exploration

Evaluate how well the workflow scales across studies and integrates with existing clinical data platforms. See the [CI/CD roadmap](ci_cd_roadmap.md) for automated testing and release plans.
