
# STEP 1: Create Confluent environment
resource "confluent_environment" "dev" {
  display_name = "dev"

  stream_governance {
    package = "ESSENTIALS"
  }
}

# STEP 2: Create Basic Kafka cluster
resource "confluent_kafka_cluster" "standard" {
  display_name = "dev-standard-cluster"

  availability = "SINGLE_ZONE"

  cloud  = var.cloud
  region = var.region

  standard {}

  environment {
    id = confluent_environment.dev.id
  }
}

#STEP 3: Call the Kafka topics module

module "kafka_topics" {
  source = "./modules/kafka-topics"

  kafka_cluster_id = confluent_kafka_cluster.standard.id
  rest_endpoint    = confluent_kafka_cluster.standard.rest_endpoint

  kafka_api_key    = var.kafka_api_key
  kafka_api_secret = var.kafka_api_secret

  topics = {
    "sandhya.payments.test" = {
      partitions   = 3
      retention_ms = "604800000"
    }

    # "payments.orders" = {
    #   partitions   = 3
    #   retention_ms = "604800000"
    # }

    # "payments.refunds" = {
    #   partitions   = 2
    #   retention_ms = "604800000"
    # }

    # "payments.notifications" = {
    #   partitions   = 2
    #   retention_ms = "86400000"
    # }

    # customers = {
    #   partitions   = 3
    #   retention_ms = "86400000"
    # }
  }
}


data "confluent_schema_registry_cluster" "dev" {

  environment {
    id = confluent_environment.dev.id
  }

  depends_on = [
    confluent_environment.dev
  ]
}
resource "confluent_subject_config" "orders" {

  schema_registry_cluster {
    id = data.confluent_schema_registry_cluster.dev.id
  }

  rest_endpoint = data.confluent_schema_registry_cluster.dev.rest_endpoint

  subject_name = "orders-value"

  compatibility_level = "BACKWARD"

  credentials {
    key    = var.schema_registry_api_key
    secret = var.schema_registry_api_secret
  }
}
resource "confluent_schema" "orders" {

  schema_registry_cluster {
    id = data.confluent_schema_registry_cluster.dev.id
  }

  rest_endpoint = data.confluent_schema_registry_cluster.dev.rest_endpoint

  subject_name = "orders-value"

  format = "AVRO"

  schema = file("${path.module}/schemas/orders.avsc")

  credentials {
    key    = var.schema_registry_api_key
    secret = var.schema_registry_api_secret
  }

  depends_on = [
    confluent_subject_config.orders
  ]
}
