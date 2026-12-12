# SQL scaffold generation

The [generator](../odm-2-0/adapters/odm_json/scaffolds/scaffold_sql.py) reads the mapping CSV and study configuration, then writes a [dbt model](../odm-2-0/studies/VEXIN-03/dbt/models/sdtm/dm.sql). Run the [manual workflow](../README.md#run-each-step-manually) to inspect the CSV first.

## Preparing the input

Under [VEXIN-03](../odm-2-0/studies/VEXIN-03/), the optional [prep_input.sql](../odm-2-0/studies/VEXIN-03/overrides/custom/dm/prep/prep_input.sql) builds `dm_input`. It joins randomized disposition records to DM by subject and checks for screen failures. Without this preprocessing file the generator uses the raw domain source.

The [preprocessing configuration](../odm-2-0/studies/VEXIN-03/overrides/custom/dm/prep/prep_config.yml) maps prepared columns to targets. For example, the prepared `raw_arm` column supplies `ARM`. Check that the join preserves one row per subject.

## Choosing a SQL expression

The generator considers targets in ordinal order, removes duplicate variable names and appends additional configured variables. It takes the first matching CSV row for each variable. The following checks run in order until one supplies an expression.

| Order | Condition | Result |
| --- | --- | --- |
| 1 | Direct mapping | Project the raw column, such as `dm_input.sex AS SEX`. |
| 2 | Derived mapping with a configured passthrough | Project the prepared column, such as `dm_input.raw_arm AS ARM`. |
| 3 | Standard variable with a SQL fragment | Use the standard derivation. |
| 4 | Custom variable with a SQL fragment | Use the study derivation, such as the checkbox logic for RACE. |
| 5 | No expression supplied | Emit a null placeholder. Some placeholders include a TODO comment. |

A standard fragment wins if both standard and custom fragments are available. An unmatched target can still receive a configured derivation. The CSV fields `Derived_Target` and `Derived_Rule` do not select SQL files.

## Changing a derivation

Paths below are relative to the study directory.

| Scope | Configuration | SQL fragment |
| --- | --- | --- |
| Standard | `config/standard_derivations.yml` | `overrides/standard/derive_<variable>.sql` |
| Study DM | `config/custom_derivations.yml` | `overrides/custom/dm/derive_<variable>.sql` |

Use lowercase variable names in filenames. Inspect [derive_race.sql](../odm-2-0/studies/VEXIN-03/overrides/custom/dm/derive_race.sql) for an example. Update the appropriate configuration and fragment, regenerate, and review the model diff before building.

### Why AGE and RFSTDTC are null in VEXIN-03

- **AGE** is listed in [standard_derivations.yml](../odm-2-0/studies/VEXIN-03/config/standard_derivations.yml). The study includes [derive_age.txt](../odm-2-0/studies/VEXIN-03/overrides/standard/derive_age.txt), but the generator looks for `derive_age.sql`. The example expression also depends on RFSTDTC.
- **RFSTDTC** has no direct source match or configured derivation. Choose the reference date according to the study requirements, then configure a standard or custom derivation and supply the corresponding SQL fragment.

Regenerate and rebuild the model after supplying the logic. Check the resulting values against the study rules, including cases where a required input is missing.

Check the resulting columns against the intended domain. The [current limitations](limitations.md) explain why supplemental fields and unresolved placeholders can appear in DM. Compare the [sample output](sample-output.md) after rebuilding.
