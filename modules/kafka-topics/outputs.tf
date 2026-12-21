output "topic_names" {
  value = keys(confluent_kafka_topic.topic)
}