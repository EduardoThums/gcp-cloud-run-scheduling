# Enable Cloud Scheduler API
resource "google_project_service" "cloud_scheduler_api" {
  project = var.project_id
  service = "cloudscheduler.googleapis.com"

  disable_dependent_services = true
  disable_on_destroy         = false
}

# Cloud Scheduler Job
resource "google_cloud_scheduler_job" "cloud_run_trigger" {
  name        = "${var.service_name}-scheduler"
  description = "Trigger Cloud Run service every minute"
  schedule    = "* * * * *"
  time_zone   = "America/Sao_Paulo"
  region      = var.region
  project     = var.project_id

  http_target {
    http_method = "GET"
    uri         = "${google_cloud_run_v2_service.default.uri}/api/ping"
  }

  depends_on = [
    google_project_service.cloud_scheduler_api,
    google_cloud_run_v2_service.default
  ]
}
