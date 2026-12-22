# Snippet lookup helpers for `<!-- weaver ... -->` markers.

def _one(matches; $kind; $value): first(matches) // error("\($kind) not found: \($value)");

def _base($items; $key; $kind; $value):
  _one(($items // [])[] | select(.[$key] == $value); $kind; $value);

# Resolved refinements include the base signal itself (id == base key); skip it.
def _refinement($items; $key; $kind; $id):
  _one(($items // [])[] | select(.id == $id and .[$key] != $id); "\($kind) refinement"; $id);

def span($type): _base(.registry.spans; "type"; "span"; $type);
def metric($name): _base(.registry.metrics; "name"; "metric"; $name);
def event($name): _base(.registry.events; "name"; "event"; $name);
def entity($type): _base(.registry.entities; "type"; "entity"; $type);
def attribute_group($id): _base(.registry.attribute_groups; "id"; "attribute group"; $id);

def span_refinement($id): _refinement(.refinements.spans; "type"; "span"; $id);
def metric_refinement($id): _refinement(.refinements.metrics; "name"; "metric"; $id);
def event_refinement($id): _refinement(.refinements.events; "name"; "event"; $id);
def entity_refinement($id): _refinement(.refinements.entities; "type"; "entity"; $id);
