variable "name_prefix" {
  type = string
}

variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "network_name" {
  type = string
}

variable "subnet_name" {
  type = string
}

variable "gke_subnet_cidr" {
  type = string
}

variable "psa_connection_id" {
  type = string
}

variable "app_sa_id" {
  description = "Full resource ID of the application GCP service account."
  type        = string
}

variable "k8s_namespace" {
  type    = string
  default = "webapp"
}

variable "k8s_service_account" {
  type    = string
  default = "webapp-sa"
}

variable "labels" {
  type = map(string)
}

output "cluster_name" {
  value = google_container_cluster.primary.name
}

output "cluster_endpoint" {
  value     = google_container_cluster.primary.endpoint
  sensitive = true
}

output "cluster_location" {
  value = google_container_cluster.primary.location
}

output "cluster_ca_certificate" {
  value     = google_container_cluster.primary.master_auth[0].cluster_ca_certificate
  sensitive = true
}
