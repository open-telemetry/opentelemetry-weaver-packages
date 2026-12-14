# Snippet lookup helpers for `<!-- weaver ... -->` markers.

def _find($reg; $ref; $key; $kind; $id):
  ([($reg // [])[] | select(.[$key] == $id)] + [($ref // [])[] | select(.id == $id)])
  | .[0] // error("\($kind) not found: \($id)");

def span($id): _find(.registry.spans; .refinements.spans; "type"; "span"; $id);
def metric($id): _find(.registry.metrics; .refinements.metrics; "name"; "metric"; $id);
def event($id): _find(.registry.events; .refinements.events; "name"; "event"; $id);
def entity($id): _find(.registry.entities; .refinements.entities; "type"; "entity"; $id);

def attribute_group($id):
  [(.registry.attribute_groups // [])[] | select(.id == $id)]
  | .[0] // error("attribute group not found: \($id)");
