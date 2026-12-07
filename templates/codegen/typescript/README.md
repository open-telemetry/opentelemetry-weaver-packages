# TypeScript Code Generation

Generates TypeScript constants for the attributes a semantic convention
registry defines.

Stability: Development
Owners: @open-telemetry/weaver-package-maintainers

> **Requires weaver 0.28.0 or later.** Older versions are untested.

## Usage

Point weaver at this package - no need to copy it into your repo. Pin a tag or
commit instead of `main` if you want reproducible output.

```bash
weaver registry generate -r ./model --v2 \
  -t 'https://github.com/open-telemetry/opentelemetry-weaver-packages.git@main[templates/codegen]' \
  typescript ./src/semconv
```

This writes `attributes.ts`, with, for each attribute:

- A key constant, e.g. `export const ATTR_HTTP_REQUEST_METHOD = 'http.request.method' as const;`.
- For a template attribute, a function that builds the key, e.g.
  ``export const ATTR_HTTP_REQUEST_HEADER = (key: string) => `http.request.header.${key}`;``.
- For an enum attribute, one constant per member, e.g.
  `export const HTTP_REQUEST_METHOD_VALUE_GET = "GET" as const;`.

Each constant carries a JSDoc block built from the definition: the brief,
`@example` for each example, `@note`, `@experimental` for anything not stable,
and `@deprecated` with the deprecation note.

Only attributes this registry defines are generated. Attributes from a
dependency stay in that dependency's own generated code, even when this
registry imports a group that uses them.

## Configuration

Set params on the command line with `--param key=value`, or in a YAML file
passed with `--params`. Values are parsed as YAML, so
`--param 'include_keys=["myapp.session.id"]'` works. The tables below list the
defaults.

### Selection

| Param | Default | Effect |
| --- | --- | --- |
| `stable_only` | `false` | Keep only stable attributes and enum members. |
| `exclude_deprecated` | `false` | Drop deprecated attributes and enum members. By default they are generated with `@deprecated`, so code that uses them keeps compiling. |
| `exclude_root_namespace` | `[]` | Namespaces to drop, e.g. `["foo", "bar"]`. |
| `include_keys` | `[]` | Attribute keys to generate. Empty generates every attribute. |
| `exclude_keys` | `[]` | Attribute keys to skip. |

### Naming

| Param | Default | Effect |
| --- | --- | --- |
| `attribute_prefix` | `ATTR_` | Prefix of each attribute key constant. Enum member constants are always `<KEY>_VALUE_<MEMBER>`. |

### Doc comments

| Param | Default | Effect |
| --- | --- | --- |
| `header_lines` | `[]` | Lines of a block comment written at the top of the file, e.g. a license. Quote lines that contain `: `, or YAML reads them as maps. |
| `package_name` | `""` | Package named in the `@experimental` text: "...breaking changes in minor releases of `<package_name>`." |
| `emphasize_rfc2119` | `false` | Bold RFC 2119 keywords (`MUST`, `SHOULD`, ...) in doc comments. |

For example, a params file for a package published as `@example/semconv`:

```yaml
params:
  header_lines:
    - "Copyright Example Authors"
    - "SPDX-License-Identifier: Apache-2.0"
  package_name: "@example/semconv"
  stable_only: true
```

## Tests

Each directory under [`tests`](tests) is a registry and the output expected
from it: [`attributes`](tests/attributes) covers the default output,
[`params`](tests/params) the selection, naming and doc comment params,
[`include-keys`](tests/include-keys) generating a few keys only, and
[`imports`](tests/imports) that imported attributes are not generated.
