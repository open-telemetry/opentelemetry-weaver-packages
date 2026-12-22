# Snippet lookup helpers for `<!-- weaver ... -->` markers.

def _one(matches; $kind; $id): first(matches) // error("\($kind) not found: \($id)");

def _base($items; $key; $kind; $id):
  _one(($items // [])[] | select(.[$key] == $id); $kind; $id);

# Resolved refinements include the base signal itself (id == base key); skip it.
def _refinement($items; $key; $kind; $id):
  _one(($items // [])[] | select(.id == $id and .[$key] != $id); "\($kind) refinement"; $id);

def span($id): _base(.registry.spans; "type"; "span"; $id);
def metric($id): _base(.registry.metrics; "name"; "metric"; $id);
def event($id): _base(.registry.events; "name"; "event"; $id);
def entity($id): _base(.registry.entities; "type"; "entity"; $id);
def attribute_group($id): _base(.registry.attribute_groups; "id"; "attribute group"; $id);

def span_refinement($id): _refinement(.refinements.spans; "type"; "span"; $id);
def metric_refinement($id): _refinement(.refinements.metrics; "name"; "metric"; $id);
def event_refinement($id): _refinement(.refinements.events; "name"; "event"; $id);
def entity_refinement($id): _refinement(.refinements.entities; "type"; "entity"; $id);
