# CI/CD roadmap

Continuous integration (CI) checks whether changes preserve the VEXIN-03 demonstration. Continuous deployment remains optional.

## Current checks

The [GitHub Actions workflow](../.github/workflows/ci.yml) runs two sets of checks.

| Check | What it verifies |
| --- | --- |
| Code and project validation | Python passes lint and compilation checks, shell scripts pass syntax checks, and dbt can parse and compile the project. |
| Study integration | dbt loads sample data, runs the models and tests, and produces a DM view with at least one row in DuckDB. |

CI builds the checked-in SQL. It does not regenerate the mapping CSV or SQL from ODM metadata. A passing run confirms that the sample model builds and passes its configured checks. It does not establish that every SDTM variable is complete or that the output is ready for submission.

## Next priorities

- Shorten the time contributors wait for feedback as the test suite grows.
- Extend integration coverage as the [project](roadmap.md) adds domains and execution environments.

## Release options

If BaaS begins publishing releases, evaluate automated packaging, compatibility checks, and approval steps before distribution.
