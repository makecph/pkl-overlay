# No dependency on an OpenAPI package

An overlay can be applied to an OpenAPI 3.0, 3.1 or 3.2 description (or any JSON/YAML document), but pkl-pantry's
`org.openapis.v3` models OpenAPI 3.0.3 only. Depending on it would type-check `update` values against the wrong
version for most target documents and force a release of every package line whenever the dependency moves. The
package therefore has no dependencies: `update` is `Any`, and `Overlay.updateConverters` lets users plug in the
renderer converters of whichever OpenAPI Pkl package matches their target document. `examples/openapi/` shows this
with pkl-pantry.

## Considered Options

- Depending on `org.openapis.v3@2.2.0` and merging its converters by default: convenient for OpenAPI 3.0, wrong
  for later versions.
