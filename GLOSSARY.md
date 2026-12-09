# Overlay

The language of the OpenAPI Overlay Specification as this project uses it: documents that describe repeatable
changes to another API description.

## Documents

**Overlay**:
A document with an ordered list of **Actions** that change a **Target document**.
_Avoid_: patch, overlay file, overlay object (except when quoting the spec)

**Target document**:
The description an **Overlay** is applied to, typically an OpenAPI description, optionally named by the
**Overlay**'s `extends`.
_Avoid_: base document, source, source document

**Package line**:
The series of releases of this package that implements one minor version of the Overlay Specification, such as
1.2.
_Avoid_: release train, branch (the branch only hosts a line)

## Actions

**Action**:
One change to the **Target document**: a **Target** plus one **Update**, **Copy** or **Remove**.
_Avoid_: operation, step, rule

**Target**:
The JSONPath query of an **Action** that selects the **Target nodes**.
_Avoid_: selector, path, target expression

**Target nodes**:
The nodes of the **Target document** selected by a **Target**; there can be zero, one or many.
_Avoid_: matches, targets

**Update**:
A value merged into, appended to, or replacing each of the **Target nodes**.
_Avoid_: patch, change, value

**Copy**:
A JSONPath query selecting one node of the **Target document** whose value is applied to each of the **Target
nodes** in the same way as an **Update**.
_Avoid_: clone, source

**Remove**:
Deleting each of the **Target nodes** from the object or array that contains it.
_Avoid_: delete, drop

**Reusable Action**:
The fields of an **Action** without a **Target**, declared once under a name so several **Action References** can
use them.
_Avoid_: template, action component

**Action Reference**:
An entry in the list of **Actions** that applies a **Reusable Action** to its own **Target**.
_Avoid_: action ref, include

## Extensions

**Specification Extension**:
A property whose name starts with `x-`, carrying data the Overlay Specification does not define.
_Avoid_: custom field, vendor extension
