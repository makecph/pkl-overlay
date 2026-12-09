# Stricter than the JSON Schema where the spec text makes extra fields pointless

The schemas allow an action to set `update`, `copy` and `remove: true` together, but the spec text says the others
then have no effect, so writing more than one is almost certainly a mistake. The modules reject these combinations
(`remove: false` combines with anything). They also require `copy` to start with `$`, like `target`, because the
spec defines it as an RFC 9535 JSONPath and every such query starts with `$`, although the schema has no pattern
for it. Documents these modules produce therefore always validate against the schema, but not every
schema-valid document can be written with them.
