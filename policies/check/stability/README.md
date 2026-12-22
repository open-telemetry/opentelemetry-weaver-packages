# Stability Policy Package

Enforces component lifecycle rules for OpenTelemetry Projects.

Stability: Development
Owners: @open-telemetry/specs-semconv-maintainers

## Usage

```bash
$ weaver registry check \
    --v2 \
    -p https://github.com/open-telemetry/opentelemetry-weaver-packages.git[policies/check/stability] \
    -r {your repository} \
    --baseline-registry {your_baseline_version}
```

For example:

```bash
$ weaver registry check \
  --v2 \
  -p https://github.com/open-telemetry/opentelemetry-weaver-packages.git[policies/check/stability] \
  -r https://github.com/open-telemetry/semantic-conventions.git[model] \
  --baseline-registry https://github.com/open-telemetry/semantic-conventions/archive/refs/tags/v$(LATEST_RELEASED_SEMCONV_VERSION).zip[model]
```

## Details

This package enforces stability restrictions for OpenTelemetry semantic-conventions projects. This includes:

- Ensuring `deprecated` blocks are accurate, and up-to-date.
  For example, all `renamed_to` deprecations should point at non-depreated values.
- Ensuring stable entities declare at least one identifying attribute.
- Ensuring a signal never claims a higher stability than any attribute it
  references, unless that attribute is `opt_in`. Stability levels are ordered
  `development`/`experimental` < `alpha` < `beta` < `release_candidate` < `stable`,
  so this catches both a stable metric referencing a development attribute and,
  e.g., a `release_candidate` span referencing a `development` attribute. The
  finding id is `stability_<signal>_lower_stability_attribute`. Public
  attribute groups are covered by this rule too (`signal` is `attribute_group`),
  since other registries may reference them; internal groups are not part of the
  resolved registry and are not checked.
- Ensuring an enum member never claims a higher stability than its attribute.
  The finding id is `stability_enum_member_higher_than_attribute`.

### Exceptions

Suppress findings with `policy.finding_filters` in `.weaver.toml`:

```toml
[[policy.finding_filters]]
exclude = ["stability_metric_lower_stability_attribute"]
signal_type = "metric"
signal_names = ["my.metric"]
```
