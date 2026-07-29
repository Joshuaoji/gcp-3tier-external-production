resource "google_redis_instance" "cache" {
  name               = "${var.name_prefix}-redis"
  tier               = "STANDARD_HA"
  memory_size_gb     = var.redis_memory_gb
  region             = var.region
  authorized_network = var.network_id
  redis_version      = "REDIS_7_0"
  display_name       = "${var.name_prefix} session cache"

  connect_mode = "PRIVATE_SERVICE_ACCESS"

  maintenance_policy {
    weekly_maintenance_window {
      day = "SUNDAY"
      start_time {
        hours   = 3
        minutes = 0
      }
    }
  }

  labels = var.labels

  depends_on = [var.psa_connection_id]
}
