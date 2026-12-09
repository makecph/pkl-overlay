# The root module is Overlay.pkl

pkl-arazzo and pkl-pantry's OpenAPI package call their root module `Document.pkl`. This package uses the spec's
name for the root object, `Overlay.pkl`, so a document reads `amends "…/openapi-overlay@<version>#/Overlay.pkl"`.
Renaming it later would break every user, so it is fixed from the first release.
