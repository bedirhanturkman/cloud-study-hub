# Cloud Study Hub

A React study dashboard for managing tasks and private files. [Recovery CI](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49061201454) passed. The [production run](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49061756518) created both functions but stopped during Lambda version discovery. The API is not connected and the UI has not been published. See [release evidence](docs/PROGRESS.md).

## Architecture

```mermaid
flowchart LR
  Azure[Azure static website] --> Browser[React and MSAL]
  Browser <--> Entra[Microsoft Entra ID]
  Browser --> Gateway[AWS HTTP API and JWT authorizer]
  Gateway --> API[Python Lambda]
  API --> DB[DynamoDB]
  Browser <-->|Signed transfers| S3[Private versioned S3]
  S3 -->|ObjectCreated| Processor[Processor Lambda]
  Processor --> DB
  Processor --> Vault[Secrets Manager]
  API --> Vault
  Browser --> GA[GA4]
```

Azure provides low-cost HTTPS hosting and tenant sign-in. AWS supplies on-demand compute, storage and events. The browser connects the clouds using CORS. MSAL uses authorization code with PKCE. The gateway checks tenant issuer, API audience and access_as_user. Lambda uses authenticated claims to isolate records.

The API issues a constrained presigned POST. The processor checks type and size, hashes the object version and signs metadata using an HMAC key retrieved through runtime IAM. Downloads require ownership and a valid signature and target the verified version. An operator initializes the secret once through the SDK outside Terraform.

## Deployment and contributions

Operator Terraform stacks manage bootstrap, identity, auth and access separately. AWS uses locked encrypted S3 state and Azure uses an Entra-authenticated blob lease. The API shell was provisioned first to scope CI rights. GitHub reviewers, branch rules and variables are managed separately from application stacks. GA4 property and stream setup is manual.

Contribute via feature branches and PRs. Install backend development requirements and run `python -m pytest -q backend/tests`. In frontend run `npm ci` then `npm run build`. Actions checks credentials, dependencies, tests, build and Terraform plans. Reviewed main deployments use OIDC and saved plans. Both workflows accept no changes or exactly the 13 approved AWS creates in the [recovery list](.github/recovery-aws-resources.txt). Publish only after AWS and HMAC verification.

## Costs and demo

Target under USD 30 total. Light use with one secret and under 1 GB stored is estimated at USD 1-2 monthly depending on traffic, logs and versions. Both providers have USD 5 budgets. Alerts do not stop services or cap spending. Attach dated AWS Cost Explorer and Azure Cost Analysis screenshots covering the project period and both alert configurations. Evidence pending. Demo video link pending.

### Azure budget operations

The [operator budget stack](infra/budget/main.tf) uses locked encrypted S3 state at budget/terraform.tfstate. The monthly subscription budget notifies Owners at USD 4 and USD 5 actual cost. Check the subscription, billing currency and existing budgets before initial deployment. From infra/budget with operator AWS and Azure sessions and ARM_SUBSCRIPTION_ID set, run `terraform init` and `terraform plan -out=budget.tfplan`. Apply only a reviewed, approved plan with `terraform apply budget.tfplan`. Existing deployments should show no changes. Keep alerts until final spend is reconciled. Before retiring the state backend, review `terraform plan -destroy -out=retire.tfplan` in this stack and apply that plan only with separate deletion approval. This removes the alert, not the monitored infrastructure.

## Cleanup

Obtain explicit approval, stop releases and preserve state backups. Export data before separately approved cleanup of versions and website assets. Review `terraform plan -destroy` in each stack and use `terraform destroy` only for approved resources with locking enabled. Retire AWS application resources before runtime roles and site-scoped grants before Azure hosting. Retire auth and identity when unused. Preserve bootstrap until remote states are migrated and verified. Account for secret recovery windows.
