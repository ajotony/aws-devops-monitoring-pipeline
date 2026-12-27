# AWS monitoring and alerting pipeline

Terraform creates an EC2 server, Ansible deploys a Prometheus stack on it with Docker Compose, and GitHub Actions runs both.

![Architecture diagram](docs/images/architecture-diagram.png)

```text
node-exporter, Flask app -> Prometheus -> Alertmanager -> email
EC2 status check         -> CloudWatch -> SNS          -> email
```

## What is in the code

- **Terraform:** S3 state with DynamoDB locking, EC2, security group, SNS topic and a CloudWatch status-check alarm.
- **Ansible:** `docker` and `monitoring` roles; SMTP settings are injected from GitHub secrets.
- **Alerts:** `InstanceDown` (a scrape target is unreachable) and `HighDiskUsage` (above 70%).
- **App:** a small Flask service exposing request, error and latency metrics. The pipeline pulls a pre-built image from Docker Hub; it does not build it.

## Run it

1. `ssh-keygen -t ed25519 -f infra_key`
2. Add repository secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `SSH_PUBLIC_KEY`, `EC2_PRIVATE_KEY`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `ALERT_EMAIL`, `ADMIN_CIDR` (your public IP, as `x.x.x.x/32`).
3. Create the state backend once: `cd terraform/bootstrap && terraform init && terraform apply`. Match the bucket name in `terraform/main/backend.tf`.
4. In GitHub, run the **Deploy Infrastructure** workflow manually.
5. Open Grafana (`:3000`), Prometheus (`:9090`), Alertmanager (`:9093`) or the app (`:8000`) on the server's IP.
6. Destroy when done: `cd terraform/main && terraform init && terraform destroy` (it asks for the same variables).

## Test the alerts

On the server: `docker stop flask-app` fires `InstanceDown` after about a minute. `scripts/disk_fill.sh` pushes the disk past the threshold; `scripts/disk_cleanup.sh` undoes it.

## Limits (demo setup, not production)

- Monitoring ports accept only `ADMIN_CIDR`. SSH is open to the internet because GitHub-hosted runners have changing addresses; Systems Manager would remove that need.
- Traffic is plain HTTP, Prometheus and Alertmanager have no authentication, and Grafana starts with its default login. Destroy the server after the demo.
- The pipeline uses long-lived AWS keys; OIDC would be better.
- Grafana dashboards are not provisioned from code, and no data is persisted.
- Image versions are not pinned.

## Screenshots

![Disk alert firing](docs/images/prometheus-alert.png)
![Node dashboard](docs/images/grafana-node.png)
![Application dashboard](docs/images/grafana-flask.png)
![Prometheus targets](docs/images/prometheus-targets.png)

## Licence

[MIT](LICENSE)
