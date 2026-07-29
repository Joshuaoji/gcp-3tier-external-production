variable "name_prefix" {
  type = string
}

variable "region" {
  type = string
}

variable "network_id" {
  type = string
}

variable "psa_connection_id" {
  type = string
}

variable "redis_memory_gb" {
  type = number
}

variable "labels" {
  type = map(string)
}

output "redis_host" {
  value = google_redis_instance.cache.host
}

output "redis_port" {
  value = google_redis_instance.cache.port
}
