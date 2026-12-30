package after_resolution

import rego.v1

# Helper to check if requirement level is opt_in
is_opt_in(level) if {
    level == "opt_in"
}
is_opt_in(level) if {
    level.opt_in
}

# Set of policy exceptions declared on a signal via
# `annotations.stability.policy_exceptions`. This mirrors the mechanism used by
# the naming_conventions package (`annotations.naming_conventions.policy_exceptions`):
# each check package reads exceptions from its own annotation namespace, and the
# exception keys are the finding ids with the leading `stability_` prefix dropped.
stability_policy_exceptions(signal) := {policy | some policy in signal.annotations.stability.policy_exceptions}

# Ranking of stability levels. Higher number == more stable.
stability_rank := {
    "development": 1,
    "experimental": 1,
    "alpha": 2,
    "beta": 3,
    "release_candidate": 4,
    "stable": 5,
}

# Rule: Stable entities must have identifying attributes.
deny contains finding if {
    some entity in input.registry.entities
    entity.stability == "stable"
    not entity.identity

    finding := {
        "id": "stability_entity_no_identity",
        "context": {},
        "message": sprintf("Stable entity '%s' has no identifying attributes", [entity.type]),
        "level": "violation",
        "signal_type": "entity",
        "signal_name": entity.type,
    }
}

deny contains finding if {
    some entity in input.registry.entities
    entity.stability == "stable"

    count(entity.identity) < 1

    finding := {
        "id": "stability_entity_no_identity",
        "context": {},
        "message": sprintf("Stable entity '%s' has no identifying attributes", [entity.type]),
        "level": "violation",
        "signal_type": "entity",
        "signal_name": entity.type,
    }
}

# Flattened view of every (signal, attribute) pair subject to the stability check.
# Entities contribute both their identity and description attributes.
# Public attribute groups are included as well.
signal_attribute contains item if {
    some metric in input.registry.metrics
    some attr in metric.attributes
    item := {"signal_type": "metric", "signal_name": metric.name, "signal": metric, "attr": attr}
}

signal_attribute contains item if {
    some event in input.registry.events
    some attr in event.attributes
    item := {"signal_type": "event", "signal_name": event.name, "signal": event, "attr": attr}
}

signal_attribute contains item if {
    some span in input.registry.spans
    some attr in span.attributes
    item := {"signal_type": "span", "signal_name": span.type, "signal": span, "attr": attr}
}

signal_attribute contains item if {
    some group in input.registry.attribute_groups
    some attr in group.attributes
    item := {"signal_type": "attribute_group", "signal_name": group.id, "signal": group, "attr": attr}
}

signal_attribute contains item if {
    some entity in input.registry.entities
    some list_name in ["identity", "description"]
    some attr in entity[list_name]
    item := {"signal_type": "entity", "signal_name": entity.type, "signal": entity, "attr": attr}
}

# Refinements are checked against their own stability and are reported by
# refinement id.
signal_attribute contains item if {
    some signal_type, collection in {"metric": "metrics", "event": "events", "span": "spans"}
    some refinement in input.refinements[collection]
    some attr in refinement.attributes
    item := {"signal_type": signal_type, "signal_name": refinement.id, "signal": refinement, "attr": attr}
}

signal_attribute contains item if {
    some refinement in input.refinements.entities
    some list_name in ["identity", "description"]
    some attr in refinement[list_name]
    item := {"signal_type": "entity", "signal_name": refinement.id, "signal": refinement, "attr": attr}
}

# Rule: A signal must not claim a higher stability than any attribute it
# references, unless that attribute is opt_in. The stable-signal case is the
# special case where the signal has the maximum rank; this rule also catches
# lower-stability mismatches such as a release_candidate signal referencing a
# development attribute.
deny contains finding if {
    some item in signal_attribute

    exception_key := sprintf("%s_lower_stability_attribute", [item.signal_type])
    not stability_policy_exceptions(item.signal)[exception_key]

    attr := item.attr
    not is_opt_in(attr.requirement_level)

    signal_rank := stability_rank[item.signal.stability]
    attr_rank := stability_rank[attr.stability]
    signal_rank > attr_rank

    finding := {
        "id": sprintf("stability_%s_lower_stability_attribute", [item.signal_type]),
        "message": sprintf("%s '%s' has stability '%s' which is higher than the stability '%s' of attribute '%s'; lower-stability attributes are only allowed at 'opt_in' requirement level", [item.signal_type, item.signal_name, item.signal.stability, attr.stability, attr.key]),
        "level": "violation",
        "context": {
            "attribute_key": attr.key,
            "attribute_stability": attr.stability,
            "signal_stability": item.signal.stability,
        },
        "signal_type": item.signal_type,
        "signal_name": item.signal_name,
    }
}

# Rule: An enum member must not be more stable than its attribute.
deny contains finding if {
    some attr in input.registry.attributes
    some member in attr.type.members
    stability_rank[member.stability] > stability_rank[attr.stability]

    finding := {
        "id": "stability_enum_member_higher_than_attribute",
        "message": sprintf("Member '%s' of the attribute '%s' has stability '%s' which is higher than the attribute stability '%s'", [member.id, attr.key, member.stability, attr.stability]),
        "level": "violation",
        "context": {
            "attribute_key": attr.key,
            "attribute_stability": attr.stability,
            "member_id": member.id,
            "member_stability": member.stability,
        },
    }
}

# Rule: An enum attribute must have at least one member as stable as the
# attribute.
deny contains finding if {
    some attr in input.registry.attributes
    members := attr.type.members
    count(members) > 0
    attr_rank := stability_rank[attr.stability]
    count([m | some m in members; stability_rank[m.stability] >= attr_rank]) == 0

    finding := {
        "id": "stability_enum_no_member_at_attribute_stability",
        "message": sprintf("Attribute '%s' has stability '%s' but none of its members is '%s'", [attr.key, attr.stability, attr.stability]),
        "level": "violation",
        "context": {
            "attribute_key": attr.key,
            "attribute_stability": attr.stability,
        },
    }
}

# Collection name and identifying field for each signal type that can be
# refined or renamed.
signal_collections := {
    "metric": {"collection": "metrics", "key": "name"},
    "event": {"collection": "events", "key": "name"},
    "span": {"collection": "spans", "key": "type"},
    "entity": {"collection": "entities", "key": "type"},
}

# Registries a refinement base can come from.
base_registries contains input.registry

base_registries contains dep.registry if {
    some dep in input.dependencies
}

# Rule: A refinement must not be more stable than the signal it refines.
deny contains finding if {
    some signal_type, info in signal_collections
    some refinement in input.refinements[info.collection]
    some registry in base_registries
    some base in registry[info.collection]
    base[info.key] == refinement[info.key]
    stability_rank[refinement.stability] > stability_rank[base.stability]

    finding := {
        "id": sprintf("stability_%s_refinement_higher_than_base", [signal_type]),
        "message": sprintf("%s refinement '%s' has stability '%s' which is higher than the stability '%s' of the refined %s '%s'", [signal_type, refinement.id, refinement.stability, base.stability, signal_type, base[info.key]]),
        "level": "violation",
        "context": {
            "base": base[info.key],
            "base_stability": base.stability,
            "refinement_stability": refinement.stability,
        },
        "signal_type": signal_type,
        "signal_name": refinement.id,
    }
}

# Rule: An attribute must not be renamed to a less stable attribute.
deny contains finding if {
    some attr in input.registry.attributes
    attr.deprecated.reason == "renamed"
    some target in input.registry.attributes
    target.key == attr.deprecated.renamed_to
    stability_rank[attr.stability] > stability_rank[target.stability]

    finding := {
        "id": "stability_attribute_renamed_to_lower_stability",
        "message": sprintf("Attribute '%s' with stability '%s' was renamed to '%s' which has lower stability '%s'", [attr.key, attr.stability, target.key, target.stability]),
        "level": "violation",
        "context": {
            "attribute_key": attr.key,
            "attribute_stability": attr.stability,
            "renamed_to": target.key,
            "renamed_to_stability": target.stability,
        },
    }
}

# Rule: An enum member must not be renamed to a less stable member.
deny contains finding if {
    some attr in input.registry.attributes
    some member in attr.type.members
    member.deprecated.reason == "renamed"
    some target in attr.type.members
    target.id == member.deprecated.renamed_to
    stability_rank[member.stability] > stability_rank[target.stability]

    finding := {
        "id": "stability_enum_member_renamed_to_lower_stability",
        "message": sprintf("Member '%s' of the attribute '%s' with stability '%s' was renamed to '%s' which has lower stability '%s'", [member.id, attr.key, member.stability, target.id, target.stability]),
        "level": "violation",
        "context": {
            "attribute_key": attr.key,
            "member_id": member.id,
            "member_stability": member.stability,
            "renamed_to": target.id,
            "renamed_to_stability": target.stability,
        },
    }
}

# Rule: A signal must not be renamed to a less stable signal.
deny contains finding if {
    some signal_type, info in signal_collections
    some signal in input.registry[info.collection]
    signal.deprecated.reason == "renamed"
    some target in input.registry[info.collection]
    target[info.key] == signal.deprecated.renamed_to
    stability_rank[signal.stability] > stability_rank[target.stability]

    finding := {
        "id": sprintf("stability_%s_renamed_to_lower_stability", [signal_type]),
        "message": sprintf("%s '%s' with stability '%s' was renamed to '%s' which has lower stability '%s'", [signal_type, signal[info.key], signal.stability, target[info.key], target.stability]),
        "level": "violation",
        "context": {
            "renamed_to": target[info.key],
            "renamed_to_stability": target.stability,
            "signal_stability": signal.stability,
        },
        "signal_type": signal_type,
        "signal_name": signal[info.key],
    }
}
