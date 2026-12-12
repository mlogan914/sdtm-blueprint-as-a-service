# Project roadmap

BaaS aims to reduce repetitive SDTM programming while keeping mapping decisions and study-specific derivations visible to reviewers.

## Demonstrated in VEXIN-03

The [sample study](../README.md#quick-start) takes ODM metadata through mapping and SQL generation to a Demographics (DM) view in DuckDB. Programmers can review the mapping and supply study-specific logic. The example still leaves some variables, including `AGE` and `RFSTDTC`, unpopulated.

## Planned work

| Area | Goal |
| --- | --- |
| Domain coverage | Generate multiple SDTM domains in one run and support supplemental qualifiers and nonstandard variables. |
| Mapping quality | Flag gaps in metadata and transformation logic before building datasets. |
| Output validation | Expand SDTM conformance checks beyond the demo's subject identifier tests. |
| Portability | Support additional data warehouses and package the workflow for command-line use. |

## Longer-term exploration

Evaluate how well the workflow scales across studies and integrates with existing clinical data platforms. See the [CI/CD roadmap](ci_cd_roadmap.md) for automated testing and release plans.
