package main_test

import rego.v1
import data.main

# GOOD: valid topic should pass
test_valid_topic if {
    plan := {
        "resource_changes": [{
            "type": "confluent_kafka_topic",
            "change": {
                "after": {
                    "topic_name": "dev.payments.orders",
                    "partitions": 3,
                    "config": {"retention.ms": "604800000"}
                }
            }
        }]
    }

    #count(main.deny with input as plan) == 0
    denied := main.deny with input as plan
    count(denied) == 0
}

# BAD: invalid topic name should be rejected
test_invalid_topic_name if {
    plan := {
        "resource_changes": [{
            "type": "confluent_kafka_topic",
            "change": {
                "after": {
                    "topic_name": "Orders",
                    "partitions": 3,
                    "config": {"retention.ms": "604800000"}
                }
            }
        }]
    }

    #count(main.deny with input as plan) > 0
    denied := main.deny with input as plan
    count(denied) > 0
}

# BAD: more than 12 partitions should be rejected
test_excessive_partitions if {
    plan := {
        "resource_changes": [{
            "type": "confluent_kafka_topic",
            "change": {
                "after": {
                    "topic_name": "dev.payments.orders",
                    "partitions": 20,
                    "config": {"retention.ms": "604800000"}
                }
            }
        }]
    }

    #count(main.deny with input as plan) > 0
    denied := main.deny with input as plan
    count(denied) > 0
}

# BAD: missing retention should be rejected
test_missing_retention if {
    plan := {
        "resource_changes": [{
            "type": "confluent_kafka_topic",
            "change": {
                "after": {
                    "topic_name": "dev.payments.orders",
                    "partitions": 3,
                    "config": {}
                }
            }
        }]
    }

    #count(main.deny with input as plan) > 0
    denied := main.deny with input as plan
    count(denied) > 0
}

# BAD: retention above 7 days should be rejected
test_excessive_retention if {
    plan := {
        "resource_changes": [{
            "type": "confluent_kafka_topic",
            "change": {
                "after": {
                    "topic_name": "dev.payments.orders",
                    "partitions": 3,
                    "config": {"retention.ms": "1209600000"}
                }
            }
        }]
    }

    #count(main.deny with input as plan) > 0
    denied := main.deny with input as plan
    count(denied) > 0
}