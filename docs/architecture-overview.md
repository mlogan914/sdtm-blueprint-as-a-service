# From an ODM study definition to an SDTM domain model

BaaS uses the CDISC Operational Data Model (ODM) as the common description of source metadata. The origin of the document is independent of the matching logic. The VEXIN-03 demonstration starts with a hand-authored file. BaaS pairs it with the SDTMIG target definitions. The [project rationale](../README.md#why-odm) illustrates how a single ODM item can identify both a raw column and a candidate SDTM target.

## Where the workflow begins

```mermaid
flowchart TD
    File["Compatible ODM supplied today"] --> ODM["ODM 2.0 XML"]
    Source["Other structured inputs"] -.-> Future["Proposed ODM generator"]
    Future -.-> ODM
    ODM --> Extract["Extract selected metadata into JSON"]
    Extract --> Match["Match and review"]
    IG["SDTMIG definitions"] --> Match
    Match --> SQL["Generate SQL"]
    Rules["Configuration and derivations"] --> SQL
    SQL --> Run["Build the domain view"]
    Data["Source records"] --> Run
```

The dashed path is planned. A future adapter would prepare the same ODM input as a human author. Source records can stay in their original storage format until execution, provided the model can read them. A programmer can review a proposed mapping before records arrive and verify the physical columns when data becomes available.

## What the adapter reads

The adapter converts ODM 2.0 XML to an internal JSON representation. The matcher uses the item identifier to infer a domain and variable, the item name to locate a source column, and selected aliases to classify mappings. These conventions depend on how the study was built. Check the [identifier assumptions](matching_logic.md#when-the-identifier-convention-works) before applying the matcher to a new document.

The adapter selects the first study and its first metadata version. It extracts item definitions, item groups and codelists. The JSON is a working subset of the source document. Keep the original XML for review.

An ODM implementation profile will specify the conventions BaaS relies on, including field identity, source column names and mapping annotations. The current prototype relies on [assumptions that it does not fully check](limitations.md#before-accepting-a-mapping).

The mapping CSV lets reviewers compare the proposed targets with the source items. A codelist in ODM can help a reviewer assess whether values need recoding. The demo does not automatically reconcile every source codelist with SDTM terminology.

## What changes across domains

A target domain determines what one output row means. In the current Demographics example, each subject has one row. A future adverse events model would need to preserve multiple events for the same subject. Reusing the DM uniqueness test there would reject legitimate records.

The reusable steps are normalization, mapping review, SQL generation and execution. Each additional domain needs its own record definition, keys, transformations and tests. The [roadmap](roadmap.md) describes the remaining work.

## Current implementation in VEXIN-03

The demonstration reads study ODM XML and bundled SDTMIG JSON, then builds one DM view in DuckDB.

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
