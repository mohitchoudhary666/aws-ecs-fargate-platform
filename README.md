# AWS ECS Fargate Platform

**A production-style AWS container platform built with Terraform and GitHub Actions.** It runs a small FastAPI service on ECS Fargate in private subnets, routes traffic through an Application Load Balancer, stores images in ECR, emits logs and metrics to CloudWatch, and deploys manually with GitHub Actions OIDC instead of long-lived AWS keys.

> Portfolio project and learning lab. The Terraform is provided for review and deployment in your own AWS account; this repository has not been deployed to a live account. Running the stack can incur AWS charges.

![Terraform](https://img.shields.io/badge/Terraform-1.9%2B-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-ECS%20%7C%20VPC%20%7C%20ECR-FF9900?logo=amazonaws&logoColor=white)
![CI](https://github.com/mohitchoudhary666/aws-ecs-fargate-platform/actions/workflows/ci.yml/badge.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

## Architecture

```mermaid
flowchart TB
  Internet((Internet)) --> ALB[Public Application Load Balancer]
  subgraph VPC[AWS VPC across two Availability Zones]
    ALB -->|HTTP :8000| ECS[ECS Fargate service in private subnets]
    ECS -->|outbound image pull| NAT[NAT Gateway]
    NAT --> IGW[Internet Gateway]
    ECS --> CW[CloudWatch Logs and metrics]
    ECS --> ECR[Amazon ECR]
    ECS -. CPU target tracking .-> ASG[Application Auto Scaling]
    ALB --> ALARM[CloudWatch 5xx alarm]
    ECS --> ALARM2[CloudWatch CPU alarm]
  end
  GH[GitHub Actions manual deploy] -->|OIDC temporary credentials| IAM[Scoped IAM deployment role]
  GH -->|build and push immutable image| ECR
  GH -->|register task definition and update service| ECS
```

## What it includes

- Terraform-managed VPC, public and private subnets across two Availability Zones, routing, an Internet Gateway, and a single NAT Gateway.
- Public ALB with a health check; Fargate tasks run in private subnets without public IP addresses. The task security group accepts application traffic only from the ALB security group.
- ECS cluster and service with deployment circuit-breaker rollback, CPU target tracking, and CloudWatch alarms for high CPU and target 5xx responses.
- ECR repository with image scanning on push, immutable release tags, and a lifecycle rule that retains the latest 20 release images.
- CloudWatch log group with 14-day retention, separate task and execution IAM roles, and a minimal FastAPI container that runs as a non-root user.
- GitHub Actions CI for Terraform format/validation and Docker image build, plus a manual deployment workflow that uses short-lived AWS OIDC credentials.

## Repository layout

```text
app.py                         FastAPI demo service and health endpoints
Dockerfile                     Non-root application image
terraform/                     VPC, ALB, ECS, ECR, IAM, autoscaling, alarms
.github/workflows/ci.yml       Format, validate, and image build checks
.github/workflows/deploy.yml   Manual OIDC image deployment
docs/oidc-setup.md             AWS trust and GitHub environment setup
docs/operations.md             Operations, health checks, and teardown
```

## Run the app locally

Requires Python 3.12+ and Docker.

```bash
docker build -t fargate-platform-demo .
docker run --rm -p 8000:8000 fargate-platform-demo
```

Open <http://localhost:8000>. Health endpoints are `/health` and `/ready`.

## Review and deploy the infrastructure

Requirements: Terraform 1.9+, AWS CLI v2, and an AWS account with permissions to create the listed services.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit allowed_http_cidrs to your public IP before deploying.
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

The Terraform deployment starts a bootstrap HTTP container so the service can become healthy before the first application release. Follow [OIDC setup](docs/oidc-setup.md), configure the GitHub `production` environment variables from Terraform outputs, and run **Actions → Deploy to ECS → Run workflow** to publish this app image.

## Security notes

- GitHub Actions gets AWS access through an OIDC trust limited to this repository's `production` environment; no static access keys are needed.
- The example workflow is manual and uses GitHub environment protection if a reviewer is configured.
- Fargate tasks have no public IP and accept inbound application traffic only from the ALB. The ALB defaults to public HTTP; `allowed_http_cidrs` can restrict clients. Use ACM and HTTPS before production.
- The task role has no application permissions. The execution role can pull images and write container logs.
- The example GitHub deployment role policy must be created by the operator and scoped to this ECR repository, ECS service, and task roles. See [OIDC setup](docs/oidc-setup.md).
- Do not commit Terraform state, real `.tfvars`, credentials, or AWS account details.

## Cost and cleanup

This stack can create ongoing charges, especially for the NAT Gateway, public IPv4 address, Application Load Balancer, and Fargate tasks. It is not guaranteed to fit within any free tier. Restrict the ALB CIDR, review the AWS pricing for your region, and destroy the stack when finished:

```bash
terraform -chdir=terraform destroy
```

See [operations and teardown](docs/operations.md) for more detail.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions that improve security, clarity, and reproducibility are welcome.

## License

MIT. See [LICENSE](LICENSE).
