# Limits of the VEXIN-03 demonstration

The [quick start](../README.md#quick-start) builds a Demographics view for a sample study. The two dbt tests check that USUBJID is present and unique. They do not establish SDTM conformance or validate the system for production use.

## Before accepting a mapping

- **Schema validation.** The [sample configuration](../odm-2-0/studies/VEXIN-03/config/paths.yml) provides `odm_xsd` directly under the environment. The [extractor](../odm-2-0/adapters/odm_json/extractors/convert_odm_xml_to_json.py) looks under `schemas.odm_xsd`, so the demo skips the automatic schema check. The bundled XML passes a separate check against the bundled XSD. Schema validity alone cannot establish that the matcher can use each item.
- **Input coverage.** The current workflow expects ODM 2.0 XML at entry. Review the selected study and metadata version, source column names and aliases before generation. No built-in CSV-to-ODM generator or complete BaaS profile validator is available yet.
- **Identifiers.** The matcher relies on meaningful domain and variable positions in item identifiers. Check [the naming assumptions](matching_logic.md) and reconcile source items that might have been skipped or overwritten.
- **Terminology.** Direct assignments pass values through. Review source and target codes, units and types separately.
- **Qualifiers.** In the [sample mapping](../odm-2-0/studies/VEXIN-03/runs/metadata/odm_to_sdtm_mapping.csv), the RACEOTH alias for IDVARVAL overwrites IDVAR because the matcher tests for the shorter substring first. The source aliases specify USUBJID and RACEOTH respectively. Verify both against the ODM before using the mapping.

## Before interpreting the output

- **Domain selection.** The [run script](../odm-2-0/bin/run_baas.sh) requests DM only. Changing the domain list or passing `--domain` alone cannot isolate a target. The generator takes the first domain in the CSV and considers variables across domains. Even with a requested domain, the [DM model](../odm-2-0/studies/VEXIN-03/dbt/models/sdtm/dm.sql) includes a null QVAL from a SUPPDM candidate. Dedicated supplemental output is incomplete.
- **Exclusions.** Check output columns manually. The generator does not independently enforce the Not_Submitted flag.
- **Derivation placeholders.** The demo lacks executable [derivations for AGE and RFSTDTC](scaffold_generation_logic.md#why-age-and-rfstdtc-are-null-in-vexin-03), so the generator emits `NULL` for both. Inspect the generated SQL for placeholders and missing fragments, including columns without TODO comments.
- **Join cardinality.** Multiple randomized disposition records for a subject could multiply rows. Check counts and the USUBJID test results after changing the seeds.

See the [worked examples](sample-output.md) and [planned improvements](roadmap.md).
