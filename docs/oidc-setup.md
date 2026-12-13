# GitHub Actions OIDC setup

The deploy workflow uses GitHub's OIDC identity token to obtain temporary AWS credentials. It does not store AWS access keys in GitHub.

## 1. Create an AWS OIDC provider

In IAM, add an OpenID Connect provider with:

- Provider URL: `https://token.actions.githubusercontent.com`
- Audience: `sts.amazonaws.com`

If your AWS account already has this provider, reuse it.

## 2. Create a deployment role

Create an IAM role for web identity and use this trust policy. Replace the repository name if you fork this project. Keep the `sub` condition restricted to the `production` GitHub environment.

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
    },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
        "token.actions.githubusercontent.com:sub": "repo:mohitchoudhary666/aws-ecs-fargate-platform:environment:production"
      }
    }
  }]
}
```

Start from [`deployment-policy.example.json`](deployment-policy.example.json). Replace the region and account ID placeholders, and adjust role, cluster, service, and repository names if you changed `project_name` or `environment`. The sample limits image pushes to the project ECR repository, service updates to the one ECS service, and `iam:PassRole` to the two ECS task roles. Review every ARN and action for your account before attaching it; do not use `AdministratorAccess`.

## 3. Configure the GitHub environment

Create a GitHub environment named `production`. Add a required reviewer before using it if you want an approval gate. Set these environment variables in the repository settings:

| Variable | Value |
| --- | --- |
| `AWS_ROLE_ARN` | ARN of the deployment role |
| `AWS_REGION` | Region used by Terraform |
| `ECR_REPOSITORY_NAME` | Value of `terraform output -raw ecr_repository_name` |
| `ECS_CLUSTER_NAME` | Value of `terraform output -raw ecs_cluster_name` |
| `ECS_SERVICE_NAME` | Value of `terraform output -raw ecs_service_name` |
| `TASK_DEFINITION_FAMILY` | Value of `terraform output -raw task_definition_family` |

Run **Actions → Deploy to ECS → Run workflow** to build and deploy the image. The workflow is manual by design; CI does not deploy or create cloud resources.
