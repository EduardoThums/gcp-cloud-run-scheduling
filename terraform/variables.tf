variable "project_id" {
  description = "The GCP project ID"
  type        = string
  default     = "solar-virtue-469212-k6"
}

variable "region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "service_name" {
  description = "The name of the Cloud Run service"
  type        = string
  default     = "my-cloud-run-app"
}

variable "container_image" {
  description = "The Docker image to deploy"
  type        = string
  default     = "docker.io/eduardothums/cloud-run-python:e9d1d546-a745-425e-8c7b-5da6446a1575"
}

variable "container_port" {
  description = "The port the container listens on"
  type        = number
  default     = 8080
}

variable "cpu_limit" {
  description = "CPU limit for the container"
  type        = string
  default     = "1000m"
}

variable "memory_limit" {
  description = "Memory limit for the container"
  type        = string
  default     = "512Mi"
}

variable "min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "Maximum number of instances"
  type        = number
  default     = 10
}
