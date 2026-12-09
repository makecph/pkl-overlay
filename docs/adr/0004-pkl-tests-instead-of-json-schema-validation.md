# Pkl tests instead of JSON Schema validation

pkl-arazzo renders its examples and validates them with `ajv`, which needs node in the devcontainer and in CI.
Overlay's schemas are small enough that every rule they contain is covered by `tests/Rules.pkl`, so this project
checks itself with `pkl test` only and keeps the schemas in `schemas/` as the reference those tests are written
against. A schema change upstream must be mirrored in the tests by hand.
