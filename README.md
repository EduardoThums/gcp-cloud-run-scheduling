# GCP Run Scheduler

A complete Infrastructure as Code (IaC) solution for deploying a scheduled Flask application on Google Cloud Platform using Cloud Run and Cloud Scheduler.

## Architecture Overview

This project creates a serverless architecture that automatically triggers a Cloud Run service on a scheduled basis:

1. **Cloud Run Service**: Hosts a Python Flask application in a container
2. **Cloud Scheduler**: Triggers the Cloud Run service every minute via HTTP requests
3. **IAM Bindings**: Ensures proper permissions for the scheduler to invoke the service

## Project Structure

```
gcp-run-scheduler/
├── src/                    # Application source code
│   ├── app.py             # Flask application with /api/ping endpoint
│   ├── Dockerfile         # Multi-stage Docker build configuration
│   ├── pyproject.toml     # Python dependencies and project metadata
│   ├── uv.lock           # Dependency lock file
│   ├── build.sh          # Build script for containerization
│   └── README.md         # Application-specific documentation
└── terraform/            # Infrastructure as Code
    ├── provider.tf       # Google Cloud provider configuration
    ├── versions.tf       # Terraform and provider version requirements
    ├── variables.tf      # Input variables and default values
    ├── cloud_run.tf      # Cloud Run service configuration
    └── cloud_schedule.tf # Cloud Scheduler job configuration
```

## Terraform Modules

### 1. Provider Configuration (`provider.tf`)

Configures the Google Cloud providers:
- **google**: Main GCP provider (~> 5.0)
- **google-beta**: Beta features provider (~> 5.0)

### 2. Cloud Run Module (`cloud_run.tf`)

Creates and configures the Cloud Run service:

**Resources:**
- `google_project_service.cloud_run_api`: Enables Cloud Run API
- `google_cloud_run_v2_service.default`: Cloud Run v2 service
- `google_cloud_run_v2_service_iam_binding.public_access`: IAM binding for public access

**Key Features:**
- **Auto-scaling**: 0-10 instances (configurable)
- **Resource limits**: 1000m CPU, 512Mi memory (configurable)
- **Public access**: Allows unauthenticated requests
- **Container port**: 8080 (configurable)
- **Traffic allocation**: 100% to latest revision

### 3. Cloud Scheduler Module (`cloud_schedule.tf`)

Creates the scheduled job to trigger the Cloud Run service:

**Resources:**
- `google_project_service.cloud_scheduler_api`: Enables Cloud Scheduler API
- `google_cloud_scheduler_job.cloud_run_trigger`: Scheduler job configuration

**Scheduling Configuration:**
- **Schedule**: `* * * * *` (every minute)
- **Time Zone**: America/Sao_Paulo
- **Target**: GET request to `/api/ping` endpoint
- **Method**: HTTP GET

## How the Schedule Works

### 1. Schedule Definition
The scheduler uses cron syntax (`* * * * *`) to run every minute:
- **Format**: `minute hour day month day_of_week`
- **Current setting**: `* * * * *` = every minute of every hour, every day

### 2. Execution Flow
```mermaid
graph LR
    A[Cloud Scheduler] -->|HTTP GET every minute| B[Cloud Run Service]
    B -->|Processes request| C[/api/ping endpoint]
    C -->|Returns response| D[Flask App Logic]
    D -->|Logs 'executed'| E[Cloud Logging]
```

### 3. Request Details
- **URL**: `{cloud_run_service_uri}/api/ping`
- **Method**: HTTP GET
- **Frequency**: Every minute
- **Time Zone**: America/Sao_Paulo (UTC-3)

### 4. Auto-scaling Behavior
- **Cold starts**: If no instances are running, Cloud Run will start a new instance
- **Warm instances**: If an instance is already warm, it processes the request immediately
- **Scale-to-zero**: Between requests, instances may scale down to 0 to save costs

## Configuration Variables

| Variable | Description | Default Value |
|----------|-------------|---------------|
| `project_id` | GCP project ID | `solar-virtue-469212-k6` |
| `region` | GCP region | `us-central1` |
| `zone` | GCP zone | `us-central1-a` |
| `service_name` | Cloud Run service name | `my-cloud-run-app` |
| `container_image` | Docker image to deploy | `docker.io/eduardothums/cloud-run-python:e9d1d546-...` |
| `container_port` | Container listening port | `8080` |
| `cpu_limit` | CPU limit per instance | `1000m` |
| `memory_limit` | Memory limit per instance | `512Mi` |
| `min_instances` | Minimum instances | `0` |
| `max_instances` | Maximum instances | `10` |

## Application Details

### Flask Application (`src/app.py`)
- **Framework**: Flask web framework
- **Endpoint**: `/api/ping` - Simple health check endpoint
- **Response**: Returns "success" string
- **Logging**: Prints 'executed' to stdout for monitoring
- **Commented Code**: Contains examples for PostgreSQL and Secret Manager integration

### Container Configuration
- **Base Image**: Chainguard Python (distroless, secure)
- **Package Manager**: UV for fast Python dependency management
- **Build Strategy**: Multi-stage build for optimized image size
- **Port**: Exposes port 8080
- **Security**: Non-root user, minimal attack surface

## Deployment

### Prerequisites
1. Google Cloud Project with billing enabled
2. Terraform >= 1.0
3. Docker (for building custom images)
4. GCP CLI authenticated

### Steps
1. **Configure variables** (optional):
   ```bash
   cd terraform/
   cp variables.tf terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

2. **Initialize Terraform**:
   ```bash
   terraform init
   ```

3. **Plan deployment**:
   ```bash
   terraform plan
   ```

4. **Apply infrastructure**:
   ```bash
   terraform apply
   ```

### Customizing the Schedule

To change the execution frequency, modify the `schedule` parameter in `cloud_schedule.tf`:

```hcl
resource "google_cloud_scheduler_job" "cloud_run_trigger" {
  # ... other configuration ...
  schedule = "0 */6 * * *"  # Every 6 hours
  # schedule = "0 9 * * 1-5"  # Weekdays at 9 AM
  # schedule = "0 0 1 * *"    # First day of every month
}
```

## Monitoring and Logging

- **Cloud Run Logs**: Available in Google Cloud Console under Cloud Run service
- **Scheduler Logs**: Available in Cloud Scheduler section
- **Application Logs**: Flask app prints 'executed' on each request
- **Metrics**: Cloud Run provides automatic metrics for requests, latency, and resource usage

## Security Considerations

- **Public Access**: The service is configured for public access (`allUsers`)
- **Container Security**: Uses distroless Chainguard images
- **Network**: Cloud Run provides automatic HTTPS termination
- **IAM**: Minimal required permissions for scheduler to invoke the service

## Cost Optimization

- **Scale-to-Zero**: Instances automatically scale down when not in use
- **Resource Limits**: CPU and memory limits prevent excessive billing
- **Efficient Container**: Multi-stage build reduces image size and startup time
- **Serverless**: Pay only for actual request processing time

## Troubleshooting

### Common Issues
1. **Service not responding**: Check Cloud Run logs for container startup errors
2. **Scheduler not triggering**: Verify IAM permissions and service URL
3. **Build failures**: Check Dockerfile and dependency versions
4. **Permission errors**: Ensure proper GCP project roles and API enablement

### Useful Commands
```bash
# Check Cloud Run service status
gcloud run services describe my-cloud-run-app --region=us-central1

# View recent logs
gcloud logs read "resource.type=cloud_run_revision" --limit=50

# Test the endpoint manually
curl -X GET https://your-service-url/api/ping
```
