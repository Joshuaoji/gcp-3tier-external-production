variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "environment" {
  description = "Environment name (e.g. production)."
  type        = string
  default     = "production"
}

variable "region" {
  description = "Primary GCP region for compute and data services."
  type        = string
  default     = "us-central1"
}

variable "zones" {
  description = "Zones used for zonal high availability within the primary region."
  type        = list(string)
  default     = ["us-central1-a", "us-central1-b", "us-central1-c"]
}

variable "app_name" {
  description = "Application name used for resource naming and labels."
  type        = string
  default     = "webapp"
}

variable "domain_name" {
  description = "Public domain served by the global load balancer (used for managed SSL)."
  type        = string
}

variable "db_tier" {
  description = "Cloud SQL machine tier."
  type        = string
  default     = "db-custom-2-8192"
}

variable "db_disk_size_gb" {
  description = "Initial Cloud SQL disk size in GB."
  type        = number
  default     = 100
}

variable "redis_memory_gb" {
  description = "Memorystore Redis memory size in GB."
  type        = number
  default     = 2
}

variable "gke_min_nodes" {
  description = "Minimum number of nodes per zone in the GKE node pool (Autopilot manages nodes; used for documentation/limits)."
  type        = number
  default     = 1
}

variable "enable_cdn" {
  description = "Enable Cloud CDN on the backend service for static and cacheable responses."
  type        = bool
  default     = true
}

variable "allowed_source_ranges" {
  description = "Optional CIDR ranges allowed through Cloud Armor (empty allows all after default deny rules)."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Common labels applied to supported resources."
  type        = map(string)
  default     = {}
}
