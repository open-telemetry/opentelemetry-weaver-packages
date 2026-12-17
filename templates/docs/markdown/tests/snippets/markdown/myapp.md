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
