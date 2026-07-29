variable "name_prefix" {
  type = string
}

variable "region" {
  type = string
}

variable "gke_subnet_cidr" {
  type = string
}

variable "gke_pods_cidr" {
  type = string
}

variable "gke_services_cidr" {
  type = string
}

variable "psa_cidr" {
  type = string
}

output "network_id" {
  value = google_compute_network.vpc.id
}

output "network_name" {
  value = google_compute_network.vpc.name
}

output "gke_subnet_name" {
  value = google_compute_subnetwork.gke.name
}

output "gke_subnet_id" {
  value = google_compute_subnetwork.gke.id
}

output "psa_connection_id" {
  value = google_service_networking_connection.psa.id
}
