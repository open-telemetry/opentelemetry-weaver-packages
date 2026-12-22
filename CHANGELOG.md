# Changelog

All notable changes to the packages in this repository are documented here.

Add your entry under `## Unreleased` in the same pull request that makes the
change. See [CONTRIBUTING.md](CONTRIBUTING.md#changelog) for details.

## Unreleased

### Templates

- `docs/markdown`: Render a span's type at the top of its doc body, the way
  entities already show theirs (`**Type:** `myapp.request``). The type was
  otherwise only visible in the page anchor. Moved the entity Type line to the
  same position for consistency between the two. A refinement (`type`/`name`
  equal to its base, not its own `id`) instead renders **Extends:** with a
  link to the base signal's own section, so refinement pages don't show the
  same unqualified type as their base with no indication they're a variant
  (fixes https://github.com/open-telemetry/opentelemetry-weaver-packages/issues/110).

- `docs/markdown`: Render a **Refines** link on span/metric/event/entity
  refinements (`span_refinements`, `metric_refinements`, `event_refinements`,
  `entity_refinements`), pointing back to the base signal's own page and
  section, so a reader looking at a refinement can navigate to the definition
  it refines (fixes https://github.com/open-telemetry/opentelemetry-weaver-packages/issues/113).
  Fixed along the way: the `event` snippet template dropped the refinement's
  `id` entirely, so an event refinement rendered as if it were the base event.
- `docs/markdown`: Render spans, metrics and entities as `Opt-In` when they set
  `annotations.advisory.opt_in: true`. The legacy signal-level
  `requirement_level: opt_in`, removed in weaver
  (https://github.com/open-telemetry/weaver/issues/1955), is still supported.
  Events no longer render a requirement level.
- `docs/markdown`: Render ``Replaced by `<renamed_to>`.`` for `renamed`
  deprecations without a `note`; weaver no longer fills it in since
  https://github.com/open-telemetry/weaver/pull/1929.
- `docs/markdown`: Scope footnote and enum value table anchors to the refinement a
  snippet selects, so several refinements of one signal on a page don't share
  anchors.
- `docs/markdown`: Document attributes and signals excluded from code generation
  (`ignore_code_generation_annotations`, on by default), skip namespace pages
  with nothing on an enabled page, and drop the empty overview table on signal
  pages where every signal is deprecated. The registry index only mentions the
  pages it generates, and empty-string examples render as `""`.
- `docs/markdown`: Anchor attributes by their key as-is (`#http.request.method`),
  so keys that differ only in `_` vs `.` don't share an anchor.
- `docs/markdown`: Keep the note of deprecated attributes, and show what to do
  instead in the stability column for every deprecated item, without the reason
  label.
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
- `docs/markdown`: Fix duplicate footnote numbers in metric sections, where the
  metric note and attribute notes were numbered separately. Numbering now
  restarts per definition, so a definition renders the same on its page and as
  a snippet.
- `docs/markdown`: Footnote readability: an attribute's requirement condition
  and note share one labeled footnote, single-line notes of 50 characters or
  less are shown inline, footnote markers link to their footnote, and `---`
  separates definitions instead of preceding enum value tables.
- `docs/markdown`: Render span `name.templates` (weaver 0.28+) after the span
  name guidelines, followed by `name.note` if set.
- `docs/markdown`: Keep deprecated enum members in values tables when
  `exclude_deprecated` is `false`, marked deprecated with their note.

### Policies

- `check/backwards-compatibility`: Checks a registry against a baseline registry
  for breaking changes.
- `check/naming_conventions`: Enforces OpenTelemetry semantic convention naming
  rules.
- `check/naming_conventions`: Report generated-constant collisions between span
  types, the same way metric, event, and entity collisions are already reported.
  ([#80](https://github.com/open-telemetry/opentelemetry-weaver-packages/pull/80))
- `check/naming_conventions`: Require the counterpart of a `_ref` attribute to
  set `annotations.value.unbounded_size: true`, and require spans, events,
  entities, and refinements that include a `_ref` attribute to also include its
  base attribute.
- `check/stability`: Enforces stability rules for attribute definition and
  usage.
- `check/stability`: Flag enum members that are more stable than their
  attribute.
- `check/entity_associations`: Checks that entity associations in a registry are
  well formed. Skips the current materialized form, whose referential integrity
  weaver already validates during resolution, and stays a back-compatible check
  for the old bare-string form.
- `check/backwards-compatibility`: Attribute group findings set `signal_type`
  to `attribute_group` and `signal_name` to the group id, so finding filters can
  target specific groups.
