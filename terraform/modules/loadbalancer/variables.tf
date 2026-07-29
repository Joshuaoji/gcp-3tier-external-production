variable "name_prefix" {
  type = string
}

variable "domain_name" {
  type = string
}

variable "armor_policy_id" {
  type = string
}

variable "enable_cdn" {
  type = bool
}

variable "health_check_port" {
  type    = number
  default = 8080
}

variable "health_check_path" {
  type    = string
  default = "/"
}

variable "neg_self_links" {
  description = "Self links of zonal NEGs created by the GKE Service (one per zone)."
  type        = list(string)
}

output "lb_ip_address" {
  value = google_compute_global_address.lb_ip.address
}

output "backend_service_id" {
  value = google_compute_backend_service.app.id
}
