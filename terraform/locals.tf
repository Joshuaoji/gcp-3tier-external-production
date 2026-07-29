locals {
  name_prefix = "${var.app_name}-${var.environment}"

  common_labels = merge(
    {
      app         = var.app_name
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels
  )

  gke_subnet_cidr   = "10.10.0.0/20"
  gke_pods_cidr     = "10.20.0.0/16"
  gke_services_cidr = "10.30.0.0/20"
  psa_cidr          = "10.40.0.0/16"
}
