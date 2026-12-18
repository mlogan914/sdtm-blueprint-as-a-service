# Design principles

## Reuse decisions captured in ODM

Use the same ODM structure whether a study team writes the definition, generates it from a library or obtains it from another system. Ask which decisions a programmer can recover from the [ODM items](../README.md#why-odm) and which require clinical judgment. For example, a governed identifier can suggest a target variable, while an item name alone cannot tell a programmer how to combine multiple responses.

## Keep metadata and observations separate

A field definition can support early programming. The observations needed to populate the dataset may arrive later or through a different system. Confirm the connection between each item and the delivered source column before relying on the output.

## Make the source of each decision visible

Keep the source column, proposed target and reason for matching together. A reviewer should be able to trace a direct field such as `SEX` through the [mapping CSV](matching_logic.md) and find the corresponding expression in the model.

## Separate shared behavior from study decisions

A generator can reuse the same rules for choosing a SQL expression across studies. The study team determines how to interpret a specific form. For example, [VEXIN-03](sample-output.md) uses study SQL to combine race checkboxes into a single result.

## Review the gaps

A model can build successfully with an empty `AGE` column. Review placeholders, check terminology and compare expected results with actual records. The [limitations](limitations.md) describe what the automated tests leave to the reviewer.

## Make changes reproducible

Keep source metadata, configuration and SQL fragments under version control. Regenerate the model after a change and inspect the differences. The [architecture overview](architecture-overview.md) shows which inputs affect each step.
