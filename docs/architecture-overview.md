# From study metadata to a DM view

BaaS uses two descriptions of the same study field. The ODM item identifies a source column and suggests a destination. The bundled SDTMIG v3.4 JSON describes the target. A programmer can inspect the proposed mapping before generating SQL.

```mermaid
flowchart TD
    ODM["Study ODM XML"] --> N["Normalize study metadata"]
    IG["Bundled SDTMIG JSON"] --> T["Normalize target definitions"]
    N --> M["Match and classify fields"]
    T --> M
    M --> CSV["Review mapping CSV"]
    CSV --> SQL["Generate a dbt model"]
    Rules["Study configuration and SQL fragments"] --> SQL
    SQL --> DBT["Run dbt"]
    Data["DM and disposition seeds"] --> DBT
    DBT --> DM["DM view in DuckDB"]
```

## Follow a field through the system

1. **Normalize.** The [extractors](../odm-2-0/adapters/odm_json/extractors/) read the study's ODM XML and local reference JSON. The demo needs no live CDISC Library connection.
2. **Match.** The [matcher](matching_logic.md) reads `IT.DM.SEX` as a candidate for `DM.SEX`. The ODM item name supplies the raw column. The resulting [CSV](../odm-2-0/studies/VEXIN-03/runs/metadata/odm_to_sdtm_mapping.csv) records a direct mapping.
3. **Review.** Check that source codes can pass through unchanged. A matching name alone cannot establish that two fields use the same values. The combined script proceeds automatically. Use the [manual steps](../README.md#run-each-step-manually) to pause after matching.
4. **Compose SQL.** The [generator](scaffold_generation_logic.md) projects `dm_input.sex AS SEX`. For `RACE`, it incorporates study SQL that evaluates multiple checkboxes. For `AGE`, the demo leaves a visible placeholder.
5. **Build and inspect.** The [dbt project](../odm-2-0/studies/VEXIN-03/dbt/README.md) builds DM from sample data. Compare [two subjects](sample-output.md) and review the [limitations](limitations.md) before interpreting the results.

## Where changes belong

The [shared adapter](../odm-2-0/adapters/odm_json/) interprets metadata and generates SQL. The [study directory](../odm-2-0/studies/VEXIN-03/) holds inputs, configuration and study-specific logic. Edit the inputs or overrides and regenerate the model so the next run preserves your change.

See the [design principles](design-principles.md) for the rationale and the [roadmap](roadmap.md) for planned coverage.
