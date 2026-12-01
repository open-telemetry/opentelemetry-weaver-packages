# Changelog

All notable changes to the packages in this repository are documented here.

Add your entry under `## Unreleased` in the same pull request that makes the
change. See [CONTRIBUTING.md](CONTRIBUTING.md#changelog) for details.

## Unreleased

### Templates

- `docs/markdown`: Generates Markdown documentation for a semantic convention
  registry - namespace-first pages for attributes, spans, metrics, events, and
  entities, plus embeddable snippet tables and configurable cross-registry
  links.
- `docs/markdown`: Add the `markdown.omit_enum_table` annotation to skip the
  enum values table where a signal pins the attribute to one value.
- `docs/markdown`: Link enum example values to their values table with
  `(see more)`.
- `docs/markdown`: Fix rendering of `entity_associations` with weaver 0.26+,
  including nested `one_of` / `all_of` expressions. Upstream entities render
  unlinked.
- `docs/markdown`: Warn about large values on attributes with
  `annotations.value.unbounded_size: true`.
- `docs/markdown`: Append `.<key>` to template attribute names, e.g.
  `http.request.header.<key>`.
- `docs/markdown`: Keep multi-line descriptions and `|` from breaking table
  rows.

### Policies

- `check/backwards-compatibility`: Checks a registry against a baseline registry
  for breaking changes.
- `check/naming_conventions`: Enforces OpenTelemetry semantic convention naming
  rules.
- `check/naming_conventions`: Require the counterpart of a `_ref` attribute to
  set `annotations.value.unbounded_size: true`, and require spans, events,
  entities, and refinements that include a `_ref` attribute to also include its
  base attribute.
- `check/stability`: Enforces stability rules for attribute definition and
  usage.
- `check/entity_associations`: Checks that entity associations in a registry are
  well formed. Skips the current materialized form, whose referential integrity
  weaver already validates during resolution, and stays a back-compatible check
  for the old bare-string form.
- `check/backwards-compatibility`: Attribute group findings set `signal_type`
  to `attribute_group` and `signal_name` to the group id, so finding filters can
  target specific groups.
