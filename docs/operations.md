# Operations and teardown

## Deployment flow

1. CI checks Terraform formatting and validation and builds the container image.
2. Terraform provisions the VPC, public ALB, private Fargate service, ECR repository, IAM roles, log group, autoscaling, and CloudWatch alarms.
3. A maintainer starts the manual deploy workflow. GitHub Actions exchanges its OIDC token for short-lived AWS credentials, pushes an immutable `release-<commit>` image, and updates the ECS task definition.
4. ECS circuit-breaker rollback and the ALB health check protect the service deployment. CPU target tracking scales the task count within configured bounds.

## Check service health

```bash
terraform -chdir=terraform output application_url
aws ecs describe-services --cluster "$(terraform -chdir=terraform output -raw ecs_cluster_name)" \
  --services "$(terraform -chdir=terraform output -raw ecs_service_name)"
aws logs tail "/ecs/fargate-platform-demo" --follow
```

Open the URL and `/health`. The project serves HTTP for a low-cost lab. Add a domain, ACM certificate, HTTPS listener, and appropriate access policy before production use.

## Cost and cleanup

This is a learning stack, not a free-tier guarantee. The Application Load Balancer, NAT Gateway, public IPv4 address, Fargate task, ECR storage, and logs can incur charges while provisioned. Restrict the ALB CIDR to your IP and destroy the stack immediately after practice.

```bash
terraform -chdir=terraform destroy
```

Review the plan and AWS account before confirming destruction. Terraform may not remove manually created GitHub settings or the IAM OIDC provider if it existed before this stack.
