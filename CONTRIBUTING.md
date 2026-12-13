# Contributing

Issues and pull requests are welcome. Keep changes focused and document how to reproduce them.

- Run `terraform fmt -recursive terraform` and `terraform validate` before proposing infrastructure changes.
- Keep IAM permissions scoped; never add long-lived cloud keys to source or workflow files.
- Do not commit Terraform state, `.tfvars` files with account details, credentials, or real service logs.
- Describe potential AWS resources and costs introduced by a change.
- This sample is not a production security baseline. Explain any change to network exposure, identity, or deployment approval behavior.
