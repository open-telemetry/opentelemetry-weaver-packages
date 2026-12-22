# MyApp

Hand-written prose the generator must leave alone.

## Request span

<!-- weaver span("myapp.request") -->
<!-- endweaver -->

## Request duration metric

<!-- weaver metric("myapp.request.duration") -->
<!-- endweaver -->

## Auth attempts metric

<!-- weaver .registry.metrics[] | select(.name == "auth.attempts") -->
<!-- endweaver -->

## Session started event

<!-- weaver event("myapp.session.started") -->
<!-- endweaver -->

## Service entity

<!-- weaver entity("myapp.service") -->
<!-- endweaver -->

## Error attribute group

<!-- weaver attribute_group("myapp.error") -->
<!-- endweaver -->

## Batch request span refinement

<!-- weaver span_refinement("myapp.request.batch") -->
<!-- endweaver -->

## Batch request duration metric refinement

<!-- weaver metric_refinement("myapp.request.duration.batch") -->
<!-- endweaver -->

## Web session started event refinement

<!-- weaver event_refinement("myapp.session.started.web") -->
<!-- endweaver -->

## Worker service entity refinement

<!-- weaver entity_refinement("myapp.service.worker") -->
<!-- endweaver -->
