# Payments Producer Service Account

resource "confluent_service_account" "payments_producer" {
  display_name = "sa-payments-producer"
  description  = "Service account for payments producer"
}

# Payments Consumer Service Account

resource "confluent_service_account" "payments_consumer" {
  display_name = "sa-payments-consumer"
  description  = "Service account for payments consumer"
}

resource "confluent_role_binding" "payments_producer_write" {

  principal = "User:${confluent_service_account.payments_producer.id}"

  role_name = "DeveloperWrite"

  #crn_pattern = "${confluent_kafka_cluster.standard.rbac_crn}/kafka=${confluent_kafka_cluster.standard.id}/topic=payments.*"
  crn_pattern = "${confluent_kafka_cluster.standard.rbac_crn}/kafka=${confluent_kafka_cluster.standard.id}/topic=*"
}

resource "confluent_role_binding" "payments_consumer_read" {

  principal = "User:${confluent_service_account.payments_consumer.id}"

  role_name = "DeveloperRead"

  crn_pattern = "${confluent_kafka_cluster.standard.rbac_crn}/kafka=${confluent_kafka_cluster.standard.id}/topic=payments.*"
}

resource "confluent_role_binding" "payments_consumer_group_read" {

  principal = "User:${confluent_service_account.payments_consumer.id}"

  role_name = "DeveloperRead"

  crn_pattern = "${confluent_kafka_cluster.standard.rbac_crn}/kafka=${confluent_kafka_cluster.standard.id}/group=payments-*"
}

# resource "confluent_api_key" "payments_producer_key" {

#   display_name = "payments-producer-api-key"

#   description = "Kafka API key for payments producer"

#   owner {
#     id          = confluent_service_account.payments_producer.id
#     api_version = confluent_service_account.payments_producer.api_version
#     kind        = confluent_service_account.payments_producer.kind
#   }

#   managed_resource {
#     id          = confluent_kafka_cluster.standard.id
#     api_version = confluent_kafka_cluster.standard.api_version
#     kind        = confluent_kafka_cluster.standard.kind

#     environment {
#       id = confluent_environment.dev.id
#     }
#   }

#   depends_on = [
#     confluent_role_binding.payments_producer_write
#   ]
# }

# resource "confluent_api_key" "payments_consumer_key" {

#   display_name = "payments-consumer-api-key"

#   description = "Kafka API key for payments consumer"

#   owner {
#     id          = confluent_service_account.payments_consumer.id
#     api_version = confluent_service_account.payments_consumer.api_version
#     kind        = confluent_service_account.payments_consumer.kind
#   }

#   managed_resource {
#     id          = confluent_kafka_cluster.standard.id
#     api_version = confluent_kafka_cluster.standard.api_version
#     kind        = confluent_kafka_cluster.standard.kind

#     environment {
#       id = confluent_environment.dev.id
#     }
#   }

#   depends_on = [
#     confluent_role_binding.payments_consumer_read,
#     confluent_role_binding.payments_consumer_group_read
#   ]
# }

# resource "confluent_api_key" "payments_producer_key_2" {

#   display_name = "payments-producer-api-key-v2"

#   description = "Rotated Kafka API key for payments producer"

#   owner {
#     id          = confluent_service_account.payments_producer.id
#     api_version = confluent_service_account.payments_producer.api_version
#     kind        = confluent_service_account.payments_producer.kind
#   }

#   managed_resource {
#     id          = confluent_kafka_cluster.standard.id
#     api_version = confluent_kafka_cluster.standard.api_version
#     kind        = confluent_kafka_cluster.standard.kind

#     environment {
#       id = confluent_environment.dev.id
#     }
#   }

#   depends_on = [
#     confluent_role_binding.payments_producer_write
#   ]
# }