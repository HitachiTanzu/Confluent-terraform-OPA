output "environment_id" {
  value = confluent_environment.dev.id
}

output "kafka_cluster_id" {
  value = confluent_kafka_cluster.standard.id
}

output "schema_registry_id" {
  value = data.confluent_schema_registry_cluster.dev.id
}

output "topic_names" {
  value = module.kafka_topics.topic_names
}

# output "payments_producer_api_key" {
#   description = "Payments producer Kafka API key"
#   value       = confluent_api_key.payments_producer_key.id
# }

# output "payments_producer_api_secret" {
#   description = "Payments producer Kafka API secret"
#   value       = confluent_api_key.payments_producer_key.secret
#   sensitive   = true
# }

# output "payments_consumer_api_key" {
#   description = "Payments consumer Kafka API key"
#   value       = confluent_api_key.payments_consumer_key.id
# }

# output "payments_consumer_api_secret" {
#   description = "Payments consumer Kafka API secret"
#   value       = confluent_api_key.payments_consumer_key.secret
#   sensitive   = true
# }

output "payments_kafka_bootstrap_endpoint" {
  description = "Standard Kafka cluster bootstrap endpoint"
  value       = confluent_kafka_cluster.standard.bootstrap_endpoint
}
# output "payments_producer_api_key_2" {
#   value = confluent_api_key.payments_producer_key_2.id
# }

# output "payments_producer_api_secret_2" {
#   value     = confluent_api_key.payments_producer_key_2.secret
#   sensitive = true
# }