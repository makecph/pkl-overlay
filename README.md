# pkl-overlay

Pkl modules for authoring [OpenAPI Overlay](https://spec.openapis.org/overlay/) documents, modelled after the
`org.openapis.v3` package in [pkl-pantry](https://github.com/apple/pkl-pantry) and our
[pkl-arazzo](https://github.com/makecph/pkl-arazzo).

```pkl
amends "package://raw.githubusercontent.com/makecph/pkl-overlay/gh-pages/openapi-overlay@1.2.0#/Overlay.pkl"

info {
  title = "Mark GET operations as safe"
  version = "1.0.0"
}

`extends` = "./openapi.yaml"

actions {
  new {
    target = "$.paths.*.get"
    update {
      ["x-safe"] = true
    }
  }
  new {
    target = "$.paths.*.get.parameters[?@.name == 'dummy']"
    remove = true
  }
}
```

Render it with `pkl eval overlay.pkl` (JSON) or `pkl eval -p pkl.outputFormat=yaml overlay.pkl` (YAML).

## Layout

- `schemas/` – upstream JSON Schemas (one per minor version) and the spec texts (refresh with `scripts/fetch-schemas.sh`)
- `*.pkl` – one module per Overlay object (`Overlay`, `Info`, `Action`, `ActionReference`, `ReusableAction`, ...)
- `examples/` – sample documents that double as tests, most of them taken from the spec
- `examples/openapi/` – a separate Pkl project that builds `update` values with pkl-pantry, see
  [Typed updates](#typed-updates-with-an-openapi-package)
- `tests/` – `pkl test` suites. `tests/Rules.pkl` covers every rule of the JSON Schema and the spec text
- `GLOSSARY.md` and `docs/adr/` – the terms this project uses and the decisions behind it
- `PklProject` – package metadata
- `.github/workflows/release.yml` and `scripts/publish-metadata.sh` – the release automation, see [Releasing](#releasing)

## Versioning

The package version tracks the Overlay minor version, `<spec major>.<spec minor>.<library revision>`:

| Package version | Overlay spec | `overlay` field accepts | Branch |
|---|---|---|---|
| `1.0.x` | 1.0 | `"1.0.0"` (default) | `1.0` |
| `1.1.x` | 1.1 | `"1.1.0"` (default) | `1.1` |
| `1.2.x` | 1.2 | `"1.2.0"` (default) | `main` |

Each line only accepts its own spec version, because each minor version has its own JSON Schema whose `overlay`
pattern only matches that version. Library fixes are patch bumps.

## What 1.2 adds over 1.1

Overlay 1.2.0 is a minor release, and its JSON Schema only accepts `overlay: "1.2.x"`, so this line only accepts
`overlay: "1.2.0"`. Use the `1.1.x` or `1.0.x` package line for earlier documents. Compared to 1.1:

- `$self` identifies the document and is the base URI for relative references such as `extends`. Neither `$self`
  nor `extends` may contain a fragment.
- `components.actions` holds **reusable actions**: the fields of an action without a `target`, plus a description of
  their own. An **action reference** (`new ActionReference { … }` in `actions`) applies one to its own `target`, and
  its `description` replaces the one in `fields`:

  ```pkl
  components {
    actions {
      ["errorResponse"] {
        fields { update { ["404"] { description = "Not Found" } } }
      }
    }
  }

  actions {
    new ActionReference {
      `$ref` = module.actionRef("errorResponse") // "#/components/actions/errorResponse"
      target = "$.paths['/items'].get.responses"
    }
  }
  ```

  `new { … }` in `actions` still creates a plain action. `module.actionRef` applies the JSON Pointer
  encoding the spec requires for names (`~` as `~0`, `/` as `~1`).

`tests/Rules.pkl` covers each of these, and `tests/Versions.pkl` covers version handling.

## What 1.1 adds over 1.0

Overlay 1.1.0 is a minor release, and its JSON Schema only accepts `overlay: "1.1.x"`, so this line only accepts
`overlay: "1.1.0"`. Use the `1.0.x` package line for 1.0.0 documents. Compared to 1.0:

- An action can `copy` a node of the target document (selected by a JSONPath) into the target nodes, instead of
  carrying an `update`. Together with `update` and `remove` this moves or renames nodes, see `examples/move.pkl`.
- Targets can select primitive nodes, which an `update` with a primitive value replaces (`examples/targeted.pkl`).
  An `update` with an array is concatenated with selected arrays.
- `info` can have a `description`.
- The spec examples changed accordingly: `targeted`, `wildcard`, `traits` and `array-modification` follow the 1.1
  versions.

`tests/Rules.pkl` covers these, and `tests/Versions.pkl` covers version handling.

## Rules beyond the JSON Schema

The modules enforce some rules that the spec text states but the JSON Schema does not (see
[ADR 0002](docs/adr/0002-stricter-than-the-schema.md)):

- An action sets at most one of `update`, `copy` and `remove = true`. The spec says the others then have no
  effect, so setting more than one is rejected as a mistake. `remove = false` combines with anything.
- `target` and `copy` must start with `$`. The rest of the JSONPath grammar is not checked.
- The `$ref` of an action reference must name a reusable action that exists in `components.actions`.
- `fields` of a reusable action cannot be an `Action` (which has a `target`).
- Extension keys must start with `x-` and live in the `extensions` mapping of the object they extend.

## Typed updates with an OpenAPI package

`update` accepts any value. Plain Pkl objects (`update { … }`) render as they are. To build update values with the
types of an OpenAPI Pkl package, such as `Operation` or `Schema` from pkl-pantry's `org.openapis.v3`, pass that
package's renderer converters through `updateConverters`, so its objects render as plain OpenAPI (for example with
their `extensions` flattened):

```pkl
amends "@overlay/Overlay.pkl"

import "@openapis/Extension.pkl" as openapi
import "@openapis/Operation.pkl"

updateConverters = openapi.converters

actions {
  new {
    target = "$.paths['/pets'].get"
    update = new Operation { summary = "List all pets" }
  }
}
```

This package deliberately does not depend on any OpenAPI package: an overlay can be applied to any version of
OpenAPI (pkl-pantry's package models 3.0.3), so you pick the package that matches your target document. See
[ADR 0003](docs/adr/0003-no-openapi-dependency.md) and the complete example in `examples/openapi/`.

## Known limitations

- **No explicit `update: null`.** The JSON Schema allows `update` to be `null`, but in Pkl a property set to `null`
  is left out of the output, so `update = null` renders as an action without `update`. Write such an action by hand
  if you need it.
- **The spec default `remove: false` is not rendered.** `remove` is only rendered when it is set.
- **JSONPath is not parsed.** Only the leading `$` of `target` and `copy` is checked.

## Tests

```sh
pkl test tests/*.pkl                            # the package
(cd examples/openapi && pkl test tests/*.pkl)   # typed updates with pkl-pantry
```

`tests/Overlay.pkl` snapshots the rendered examples in `tests/Overlay.pkl-expected.pcf`. After changing an example,
run `pkl test --overwrite tests/Overlay.pkl` and review the diff.

## Branches and cherry-picking

Each package line lives on its own branch: `1.0` holds the `1.0.x` line, `1.1` the `1.1.x` line and `main` the
`1.2.x` line. The lines were built in that order, so they share history, but they drift apart where the specs differ
(`Overlay`, `ActionFields`, `Info` and others). Merging between the branches is not useful; move fixes with
`git cherry-pick` instead:

1. Fix the problem on the oldest branch it applies to, with tests, and check that the fix is valid for the other spec
   versions (compare the schemas in `schemas/`).
2. Commit it on its own, so the commit can be picked cleanly.
3. `git switch` to each newer branch and `git cherry-pick <sha>`. Expect conflicts in files that differ between the
   lines. Resolve them by applying the same intent, not by taking either side whole.
4. Run the tests on every branch.
5. Release each line separately by bumping the library revision (the patch part) in `PklProject` and tagging
   `v<version>` on that branch.

Changes that rely on something only newer specs have stay on those branches. Anything that is part of 1.2 only,
such as reusable actions, is not picked back to `1.1` or `1.0`.

## Releasing

Pkl fetches the metadata for `package://raw.githubusercontent.com/makecph/pkl-overlay/gh-pages/openapi-overlay@<version>`
from `https://raw.githubusercontent.com/makecph/pkl-overlay/gh-pages/openapi-overlay@<version>` and then downloads the
zip from the `packageZipUrl` in it.
GitHub does not serve metadata at a `github.com` URL, so the metadata files live on the `gh-pages` branch and are read
through `raw.githubusercontent.com`, while the zip comes from the GitHub release. GitHub Pages is not used. Raw files
can be cached for a few minutes, so a new version may take that long to resolve after a release.

### Release flow

Each package line is released on its own, from its own branch (`1.0`, `1.1` or `main`). Pushing a tag is what starts
a release; `.github/workflows/release.yml` does the rest.

```
 bump version in PklProject ──▶ commit ──▶ git tag v<version> ──▶ git push origin v<version>
                                                                             │
        ┌────────────────────────────────────────────────────────────────────┘
        ▼
 release workflow
   1. check that the tag matches the version in PklProject
   2. pkl test, for the package and for examples/openapi
   3. pkl project package
   4. create the GitHub release and attach the zip, the metadata and their checksums
        (a pre-release when the version has a suffix such as -alpha.1)
   5. scripts/publish-metadata.sh adds the metadata file to the gh-pages branch
        │
        ▼
 users can import the package
   amends "package://raw.githubusercontent.com/makecph/pkl-overlay/gh-pages/openapi-overlay@<version>#/Overlay.pkl"
```

To release, on the branch of the line:

1. Make sure everything to release is committed, and that fixes meant for several lines are on all their branches
   (see [Branches and cherry-picking](#branches-and-cherry-picking)).
2. Bump `version` in `PklProject`, run `pkl project resolve examples/openapi` (that project depends on the package
   in the working tree, and its tests fail while its `PklProject.deps.json` names the old version), and commit.
3. Tag the commit `v<version>` and push the tag, for example
   `git tag v1.2.0-alpha.1 && git push origin v1.2.0-alpha.1`.
4. Watch the run in the repository's Actions tab, then check the release page. A quick check that the package
   resolves is `pkl eval` on a document that amends the package.

### Version numbers

The first releases of each line are alphas: `1.0.0-alpha.1` on `1.0`, `1.1.0-alpha.1` on `1.1` and `1.2.0-alpha.1` on
`main`. Follow with `-alpha.2` and so on, then drop the suffix for the stable release (`1.2.0`). After that, a library
fix is a patch bump (`1.2.1`). A published version is never moved or re-tagged. If something is wrong with it,
release the next version.

### One-time setup

- Under Settings, Actions, General, give workflows **read and write permissions**, so the workflow can create
  releases and push to `gh-pages`. The branch is created by the first release, so do not create it by hand.

### When a release fails

- **The run fails before the release is created** (the tag does not match `PklProject`, or a test fails): fix the
  problem on the branch, delete the tag (`git tag -d v<version> && git push --delete origin v<version>`), and tag
  again.
- **The release exists but the metadata was not published**: run
  `scripts/publish-metadata.sh <version> <directory with the built package>` by hand, or download the metadata
  file from the release and add it to the root of `gh-pages`.
- **Releasing by hand**: run `pkl project package --skip-publish-check --output-path .out .` (the flag is needed
  because the publish check looks for an already-published zip at `packageZipUrl`, which does not exist yet for a
  new version), attach the zip to a GitHub release for the tag, and run
  `scripts/publish-metadata.sh <version> .out`.

## License

Copyright 2026 Make Copenhagen ApS. Licensed under the [Apache License 2.0](LICENSE).
