# Backwards Compatibility Policies

This package provides backwards compatibility guarantees required by OpenTelemetry projects.

Stability: Development
Owners: @open-telemetry/specs-semconv-maintainers

## Details

This package checks the current registry against a baseline registry and reports
breaking changes to attributes, metrics, entities, events, spans, and public
attribute groups.

## Usage

```bash
$ weaver registry check \
    -p https://github.com/open-telemetry/opentelemetry-weaver-packages.git[policies/check/backwards-compatibility] \
    -r {your repository} \
    --baseline-registry {your_baseline_version}
```

## Exceptions

Suppress findings with `policy.finding_filters` in `.weaver.toml`. For example,
when a span becomes a refinement:

```toml
[[policy.finding_filters]]
exclude = ["compatibility_span_missing"]
signal_type = "span"
signal_names = ["aws.lambda.server"]
```
