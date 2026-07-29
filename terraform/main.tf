module "networking" {
  source = "./modules/networking"

  name_prefix       = local.name_prefix
  region            = var.region
  gke_subnet_cidr   = local.gke_subnet_cidr
  gke_pods_cidr     = local.gke_pods_cidr
  gke_services_cidr = local.gke_services_cidr
  psa_cidr          = local.psa_cidr

  depends_on = [google_project_service.required]
}

module "security" {
  source = "./modules/security"

  name_prefix           = local.name_prefix
  project_id            = var.project_id
  allowed_source_ranges = var.allowed_source_ranges
}

module "gke" {
  source = "./modules/gke"

  name_prefix       = local.name_prefix
  project_id        = var.project_id
  region            = var.region
  network_name      = module.networking.network_name
  subnet_name       = module.networking.gke_subnet_name
  gke_subnet_cidr   = local.gke_subnet_cidr
  psa_connection_id = module.networking.psa_connection_id
  app_sa_id         = module.security.app_sa_id
  labels            = local.common_labels

  depends_on = [google_project_service.required]
}

module "database" {
  source = "./modules/database"

  name_prefix       = local.name_prefix
  region            = var.region
  network_id        = module.networking.network_id
  psa_connection_id = module.networking.psa_connection_id
  db_tier           = var.db_tier
  db_disk_size_gb   = var.db_disk_size_gb
  labels            = local.common_labels
}

module "cache" {
  source = "./modules/cache"

  name_prefix       = local.name_prefix
  region            = var.region
  network_id        = module.networking.network_id
  psa_connection_id = module.networking.psa_connection_id
  redis_memory_gb   = var.redis_memory_gb
  labels            = local.common_labels
}

module "loadbalancer" {
  source = "./modules/loadbalancer"

  name_prefix     = local.name_prefix
  domain_name     = var.domain_name
  armor_policy_id = module.security.armor_policy_id
  enable_cdn      = var.enable_cdn
  neg_self_links  = local.gke_neg_self_links

  depends_on = [
    kubernetes_service_v1.webapp,
    time_sleep.wait_for_neg,
  ]
}
