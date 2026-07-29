output "gke_node_sa_email" {
  value = google_service_account.gke_nodes.email
}

output "app_sa_email" {
  value = google_service_account.app.email
}

output "app_sa_id" {
  value = google_service_account.app.id
}

output "cloud_sql_sa_email" {
  value = google_service_account.cloud_sql.email
}

output "armor_policy_id" {
  value = google_compute_security_policy.armor.id
}
