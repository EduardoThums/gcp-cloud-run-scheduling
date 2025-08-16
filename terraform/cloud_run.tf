
resource "google_project_service" "cloud_run_api" {
  project = var.project_id
  service = "run.googleapis.com"

  disable_dependent_services = true
  disable_on_destroy         = false
}

# Cloud Run v2 Service
resource "google_cloud_run_v2_service" "default" {
  # depends_on = [google_project_service.cloud_run_api]

  name     = var.service_name
  location = var.region
  project  = var.project_id
  # uri = null

  template {
    containers {
      image = var.container_image

      ports {
        container_port = var.container_port
      }

      #   env {
      #     name  = "PORT"
      #     value = tostring(var.container_port)
      #   }

      resources {
        limits = {
          cpu    = var.cpu_limit
          memory = var.memory_limit
        }
      }
    }

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  ingress = "INGRESS_TRAFFIC_ALL"

  depends_on = [
    google_project_service.cloud_run_api,
  ]
}

# IAM policy binding to allow public access
resource "google_cloud_run_v2_service_iam_binding" "public_access" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.default.name
  role     = "roles/run.invoker"
  members  = ["allUsers"]
}