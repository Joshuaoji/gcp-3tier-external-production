output "global_load_balancer_ip" {
  description = "Anycast IP for the global HTTPS load balancer. Point your DNS A record here."
  value       = module.loadbalancer.lb_ip_address
}

output "gke_cluster_name" {
  description = "GKE Autopilot cluster name."
  value       = module.gke.cluster_name
}

output "gke_cluster_location" {
  description = "GKE cluster region."
  value       = module.gke.cluster_location
}

output "cloud_sql_connection_name" {
  description = "Cloud SQL instance connection name for the Cloud SQL Auth Proxy."
  value       = module.database.instance_connection_name
}

output "cloud_sql_private_ip" {
  description = "Private IP of the Cloud SQL instance (VPC access only)."
  value       = module.database.instance_private_ip
}

output "redis_host" {
  description = "Memorystore Redis host (private VPC)."
  value       = module.cache.redis_host
}

output "redis_port" {
  description = "Memorystore Redis port."
  value       = module.cache.redis_port
}

output "db_password_secret_id" {
  description = "Secret Manager secret ID containing the database password."
  value       = module.database.db_password_secret_id
}

output "app_service_account_email" {
  description = "GCP service account email bound to the application via Workload Identity."
  value       = module.security.app_sa_email
}
