# One package line per Overlay minor version

Overlay 1.0, 1.1 and 1.2 each have their own JSON Schema, and the `overlay` field pattern of each schema accepts
only its own minor version, so a single module set cannot describe all three without version switches everywhere.
As in pkl-arazzo, each minor version gets its own package line on its own branch (`1.0`, `1.1`, and `main` for the
newest), and fixes move between them with `git cherry-pick`.
