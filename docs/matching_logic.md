# ODM to SDTM matching

The [matcher](../odm-2-0/adapters/odm_json/matchers/match_odm_to_sdtm.py) produces candidate mappings for review. Start with the [VEXIN-03 CSV](../odm-2-0/studies/VEXIN-03/runs/metadata/odm_to_sdtm_mapping.csv) and the [study ODM](../odm-2-0/studies/VEXIN-03/inputs/odm/VEXIN-03/odm.xml).

## When the identifier convention works

The study designer must control how item identifiers are assigned. For `IT.DM.SEX`, the matcher splits on periods and uses the second and third parts as the domain and variable. It takes the uppercased item name as the physical source column.

| Example | Interpretation |
| --- | --- |
| `IT.DM.SEX` | Look up `SEX` in DM. |
| `IT.DM.RACE_WHITE` | A checkbox can contribute to `RACE` through a derivation alias. |
| `IT.12345` | Fewer than three parts. The parser skips the item. |

Check identifier conventions before using a new study definition. Extra suffixes do not distinguish keys. When two items produce the same key, the later one replaces the earlier entry. Opaque identifiers require a separate mapping strategy.

## How rows are selected

1. Collect domain and variable pairs from the ODM items.
2. For each target definition in a represented domain, look for the same pair. Retain target definitions with no source match so gaps are visible.
3. Revisit source items outside that target list. Include those marked as derived inputs or supplemental qualifiers. Other source-only items can be absent from the CSV.

A CSV row represents a mapping candidate. Several rows can contribute to one target. Compare the source inventory with the CSV separately if you need to account for every collected field.

## Classifications and aliases

| Mapping_Type | Match_Type | Meaning for review |
| --- | --- | --- |
| Direct | OID | The key matched. Check type, units and terminology before accepting a direct projection. |
| Derived | Alias.Derivation | Inspect the contributing fields and confirm that SQL exists for the target. |
| SUPPQUAL | Alias.SUPP | Review the proposed qualifier and parent link. The demo does not build SUPPDM. |
| Unmatched | Missing | No ODM item matched the target key. A configured derivation may still supply it. |
| Not_Submitted | Alias.NotSubmitted | The item carries an exclusion flag. Verify the output independently. |

The ODM alias context `DERIVATION_TARGET` supplies the CSV field `Derived_Target`. The separate context `DERIVATION_RULE` supplies `Derived_Rule`. The generator does not execute a rule by this field. For example, the AGE row names a rule but the [generated model](../odm-2-0/studies/VEXIN-03/dbt/models/sdtm/dm.sql) contains `NULL AS AGE`.

`SUPPQUAL.*` contexts describe qualifier metadata. `NOT_SUBMITTED` sets an exclusion flag. Review conflicting aliases in the original ODM because later aliases can change the classification.

## CSV field reference

| Fields | What to inspect |
| --- | --- |
| ItemOID, ODM_Domain, ODM_Variable, Raw_Input_Name | Original identifier, parsed key and physical source name |
| Alias_Context, Alias_Name, Alias_Label | Selected alias details where populated. These fields do not retain every alias. |
| Mapping_Type, Match_Type, Derived_Target, Derived_Rule | Classification, evidence and derivation metadata |
| SDTM_Domain, SDTM_Variable, SDTM_Label, Ordinal | Target identity and display order |
| Core, Role, Datatype, Description, CodeList, SDTM_Path | Reference metadata for checking the proposed mapping |
| QNAM, QLABEL, IDVAR, IDVARVAL, Not_Submitted | Qualifier details and submission flag |

## Review before generation

Filter the CSV to `SDTM_Variable = RACE` to see how multiple inputs relate to one target. Compare the rows with the [custom derivation](../odm-2-0/studies/VEXIN-03/overrides/custom/dm/derive_race.sql). Then check the [known qualifier issue](limitations.md) and follow the [SQL generation rules](scaffold_generation_logic.md).
