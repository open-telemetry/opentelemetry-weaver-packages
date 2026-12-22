# MyApp span refinements

<!-- weaver (.registry.spans | map(.type)) as $local_types | .refinements.spans[] | select(.id == "myapp.request.upstream_extension") | . as $s | $s + {base_is_local: ($local_types | contains([$s.type]))} -->
<!-- endweaver -->
