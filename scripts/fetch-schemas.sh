#!/usr/bin/env bash
# Re-downloads the published Overlay JSON Schemas and the spec texts into ./schemas
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p schemas
curl -fsSL https://spec.openapis.org/overlay/1.0/schema/2026-04-01 -o schemas/overlay-1.0.schema.json
curl -fsSL https://spec.openapis.org/overlay/1.1/schema/2026-04-01 -o schemas/overlay-1.1.schema.json
curl -fsSL https://spec.openapis.org/overlay/1.2/schema/2026-08-08 -o schemas/overlay-1.2.schema.json
for version in 1.0.0 1.1.0 1.2.0; do
  curl -fsSL "https://raw.githubusercontent.com/OAI/Overlay-Specification/main/versions/$version.md" -o "schemas/overlay-$version.md"
done
