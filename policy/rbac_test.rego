package main_test

import rego.v1
import data.main

# GOOD: scoped DeveloperWrite role should pass
test_valid_rbac if {
    plan := {
        "resource_changes": [{
            "type": "confluent_role_binding",
            "change": {
                "after": {
                    "principal": "User:sa-payments-producer",
                    "role_name": "DeveloperWrite",
                    "crn_pattern": "crn://confluent.cloud/organization=abc/environment=dev/cloud-cluster=lkc123/kafka=lkc123/topic=payments.orders"
                }
            }
        }]
    }

    #count(main.deny with input as plan) == 0
    denied := main.deny with input as plan
    count(denied) == 0
}

# BAD: wildcard binding should be rejected
test_wildcard_rbac if {
    plan := {
        "resource_changes": [{
            "type": "confluent_role_binding",
            "change": {
                "after": {
                    "principal": "User:sa-payments-producer",
                    "role_name": "DeveloperWrite",
                    "crn_pattern": "crn://confluent.cloud/organization=abc/environment=dev/cloud-cluster=lkc123/kafka=lkc123/topic=*"
                }
            }
        }]
    }

    #count(main.deny with input as plan) > 0
    denied := main.deny with input as plan
    count(denied) > 0
}

# BAD: CloudClusterAdmin for application service account
test_cloud_cluster_admin if {
    plan := {
        "resource_changes": [{
            "type": "confluent_role_binding",
            "change": {
                "after": {
                    "principal": "User:sa-payments-producer",
                    "role_name": "CloudClusterAdmin",
                    "crn_pattern": "crn://confluent.cloud/organization=abc/environment=dev/cloud-cluster=lkc123"
                }
            }
        }]
    }

    #count(main.deny with input as plan) > 0
    denied := main.deny with input as plan
    count(denied) > 0
}

# BAD: OrganizationAdmin for application service account
test_organization_admin if {
    plan := {
        "resource_changes": [{
            "type": "confluent_role_binding",
            "change": {
                "after": {
                    "principal": "User:sa-payments-producer",
                    "role_name": "OrganizationAdmin",
                    "crn_pattern": "crn://confluent.cloud/organization=abc"
                }
            }
        }]
    }

    #count(main.deny with input as plan) > 0
    denied := main.deny with input as plan
    count(denied) > 0
}