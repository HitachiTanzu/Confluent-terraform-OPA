package main

import rego.v1

# Rule 1: Validate topic naming convention
deny contains msg if {
    some rc in input.resource_changes
    rc.type == "confluent_kafka_topic"
    rc.change.after != null

    after := rc.change.after
    name := object.get(after, "topic_name", "")

    not regex.match(
        "^(dev|qa|prd)\\.(payments|cards|lending)\\.[a-z0-9-]+$",
        name
    )

    msg := sprintf(
        "Invalid topic name '%s'. Expected format: dev|qa|prd.payments|cards|lending.topic-name",
        [name]
    )
}

# Rule 2: Maximum 12 partitions
deny contains msg if {
    some rc in input.resource_changes
    rc.type == "confluent_kafka_topic"
    rc.change.after != null

    after := rc.change.after
    partitions := object.get(after, "partitions", 0)

    partitions > 12

    name := object.get(after, "topic_name", "unknown")

    msg := sprintf(
        "Topic '%s' has %v partitions. Maximum allowed is 12.",
        [name, partitions]
    )
}

# Rule 3: Retention must be explicitly configured
deny contains msg if {
    some rc in input.resource_changes
    rc.type == "confluent_kafka_topic"
    rc.change.after != null

    after := rc.change.after
    config := object.get(after, "config", {})

    #not object.get(config, "retention.ms", null)
    retention := object.get(config, "retention.ms", null)
    retention == null

    name := object.get(after, "topic_name", "unknown")

    msg := sprintf(
        "Topic '%s' must explicitly configure retention.ms.",
        [name]
    )
}

# Rule 4: Retention cannot exceed 7 days
deny contains msg if {
    some rc in input.resource_changes
    rc.type == "confluent_kafka_topic"
    rc.change.after != null

    after := rc.change.after
    config := object.get(after, "config", {})
    retention_raw := object.get(config, "retention.ms", null)
    retention := to_number(retention_raw)

    retention > 604800000

    name := object.get(after, "topic_name", "unknown")

    msg := sprintf(
        "Topic '%s' retention is %v ms. Maximum allowed is 604800000 ms (7 days).",
        [name, retention]
    )
}