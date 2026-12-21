package main

import rego.v1

# Rule 1: Reject wildcard role bindings
deny contains msg if {
    some rc in input.resource_changes
    rc.type == "confluent_role_binding"
    rc.change.after != null

    after := rc.change.after
    crn := object.get(after, "crn_pattern", "")

    endswith(crn, "=*")

    msg := sprintf(
        "Wildcard RBAC binding is not allowed: %s",
        [crn]
    )
}

# Rule 2: Reject excessive roles for application service accounts
deny contains msg if {
    some rc in input.resource_changes
    rc.type == "confluent_role_binding"
    rc.change.after != null

    after := rc.change.after

    principal := object.get(after, "principal", "")
    role := object.get(after, "role_name", "")

    # Assumes application service-account principals use User:sa-...
    startswith(principal, "User:sa-")

    role == "CloudClusterAdmin"

    msg := sprintf(
        "Application service account '%s' cannot have role '%s'.",
        [principal, role]
    )
}

deny contains msg if {
    some rc in input.resource_changes
    rc.type == "confluent_role_binding"
    rc.change.after != null

    after := rc.change.after

    principal := object.get(after, "principal", "")
    role := object.get(after, "role_name", "")

    startswith(principal, "User:sa-")

    role == "OrganizationAdmin"

    msg := sprintf(
        "Application service account '%s' cannot have role '%s'.",
        [principal, role]
    )
}