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

variable "db_tier" {
  type = string
}

variable "db_disk_size_gb" {
  type = number
}

variable "database_name" {
  type    = string
  default = "app"
}

variable "database_user" {
  type    = string
  default = "app"
}

variable "labels" {
  type = map(string)
}

output "instance_connection_name" {
  value = google_sql_database_instance.primary.connection_name
}

output "instance_private_ip" {
  value = google_sql_database_instance.primary.private_ip_address
}

output "database_name" {
  value = google_sql_database.app.name
}

output "database_user" {
  value = google_sql_user.app.name
}

output "db_password_secret_id" {
  value = google_secret_manager_secret.db_password.secret_id
}
