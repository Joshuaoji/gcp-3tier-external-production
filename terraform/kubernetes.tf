data "google_client_config" "default" {}

provider "kubernetes" {
  host  = "https://${module.gke.cluster_endpoint}"
  token = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(
    module.gke.cluster_ca_certificate
  )
}

resource "kubernetes_namespace_v1" "webapp" {
  metadata {
    name = "webapp"
    labels = {
      app = var.app_name
    }
  }

  depends_on = [module.gke]
}

resource "kubernetes_service_account_v1" "webapp" {
  metadata {
    name      = "webapp-sa"
    namespace = kubernetes_namespace_v1.webapp.metadata[0].name
    annotations = {
      "iam.gke.io/gcp-service-account" = module.security.app_sa_email
    }
  }
}

resource "kubernetes_config_map_v1" "webapp" {
  metadata {
    name      = "webapp-config"
    namespace = kubernetes_namespace_v1.webapp.metadata[0].name
  }

  data = {
    DB_HOST        = module.database.instance_private_ip
    DB_NAME        = module.database.database_name
    DB_USER        = module.database.database_user
    REDIS_HOST     = module.cache.redis_host
    REDIS_PORT     = tostring(module.cache.redis_port)
    DB_SECRET_NAME = module.database.db_password_secret_id
  }
}

resource "kubernetes_manifest" "backend_config" {
  manifest = {
    apiVersion = "cloud.google.com/v1"
    kind       = "BackendConfig"
    metadata = {
      name      = "webapp-backend-config"
      namespace = kubernetes_namespace_v1.webapp.metadata[0].name
    }
    spec = {
      healthCheck = {
        checkIntervalSec   = 10
        timeoutSec         = 5
        healthyThreshold   = 2
        unhealthyThreshold = 3
        type               = "HTTP"
        requestPath        = "/"
        port               = 8080
      }
      connectionDraining = {
        drainingTimeoutSec = 300
      }
      timeoutSec = 30
    }
  }
}

resource "kubernetes_deployment_v1" "webapp" {
  metadata {
    name      = "webapp"
    namespace = kubernetes_namespace_v1.webapp.metadata[0].name
    labels = {
      app = "webapp"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "webapp"
      }
    }

    template {
      metadata {
        labels = {
          app = "webapp"
        }
      }

      spec {
        service_account_name = kubernetes_service_account_v1.webapp.metadata[0].name

        container {
          name  = "webapp"
          image = "us-docker.pkg.dev/google-samples/containers/gke/hello-app:2.0"

          port {
            container_port = 8080
          }

          env_from {
            config_map_ref {
              name = kubernetes_config_map_v1.webapp.metadata[0].name
            }
          }

          resources {
            requests = {
              cpu    = "250m"
              memory = "256Mi"
            }
            limits = {
              cpu    = "1000m"
              memory = "512Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/"
              port = 8080
            }
            initial_delay_seconds = 10
            period_seconds        = 15
          }

          readiness_probe {
            http_get {
              path = "/"
              port = 8080
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }
        }

        topology_spread_constraint {
          max_skew           = 1
          topology_key       = "topology.kubernetes.io/zone"
          when_unsatisfiable = "DoNotSchedule"
          label_selector {
            match_labels = {
              app = "webapp"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_horizontal_pod_autoscaler_v2" "webapp" {
  metadata {
    name      = "webapp"
    namespace = kubernetes_namespace_v1.webapp.metadata[0].name
  }

  spec {
    scale_target_ref {
      api_version = "apps/v1"
      kind        = "Deployment"
      name        = kubernetes_deployment_v1.webapp.metadata[0].name
    }

    min_replicas = 2
    max_replicas = 20

    metric {
      type = "Resource"
      resource {
        name = "cpu"
        target {
          type                = "Utilization"
          average_utilization = 70
        }
      }
    }

    metric {
      type = "Resource"
      resource {
        name = "memory"
        target {
          type                = "Utilization"
          average_utilization = 80
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "webapp" {
  metadata {
    name      = "webapp"
    namespace = kubernetes_namespace_v1.webapp.metadata[0].name
    annotations = {
      "cloud.google.com/neg"            = jsonencode({ ingress = true })
      "cloud.google.com/backend-config" = jsonencode({ default = "webapp-backend-config" })
    }
  }

  spec {
    type = "ClusterIP"

    selector = {
      app = "webapp"
    }

    port {
      name        = "http"
      port        = 80
      target_port = 8080
    }
  }

  depends_on = [kubernetes_manifest.backend_config]
}

resource "time_sleep" "wait_for_neg" {
  depends_on = [kubernetes_service_v1.webapp]

  create_duration = "120s"

  triggers = {
    service_uid = kubernetes_service_v1.webapp.metadata[0].uid
  }
}

data "kubernetes_service_v1" "webapp_neg" {
  metadata {
    name      = kubernetes_service_v1.webapp.metadata[0].name
    namespace = kubernetes_namespace_v1.webapp.metadata[0].name
  }

  depends_on = [time_sleep.wait_for_neg]
}

locals {
  neg_status_raw = try(
    data.kubernetes_service_v1.webapp_neg.metadata[0].annotations["cloud.google.com/neg-status"],
    "{}"
  )
  neg_status = try(jsondecode(local.neg_status_raw), {})

  gke_neg_self_links = distinct(compact(flatten([
    for port, neg in try(local.neg_status.network_endpoint_groups, {}) : (
      can(keys(neg)[0]) && !startswith(tostring(keys(neg)[0]), "http") ? values(neg) : [tostring(neg)]
    )
  ])))
}
