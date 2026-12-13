# Cloud Study Hub

A React study dashboard for managing tasks and private files. [Open the live dashboard](https://cshweb1jzpe9no.z16.web.core.windows.net/) with your tenant Microsoft account. See [release evidence and pending user tests](docs/PROGRESS.md).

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

Contribute via feature branches and PRs. Install backend development requirements and run `python -m pytest -q backend/tests`. In frontend run `npm ci` then `npm run build`. Actions checks credentials, dependencies, tests, build and Terraform plans. Reviewed main deployments use OIDC and saved plans. The [release check](.github/check-release.sh) accepts no changes or exactly one JWT file deletion route and two code-only updates matching the reviewed ZIP digest. Apply reviewed runtime permissions separately before merging this feature. The first release used publish-site.yml after AWS deployment and HMAC initialization. SITE_PUBLISH_ENABLED is now true for subsequent successful main deployments with production review. Review the recovery guard before changing infrastructure.

## Costs and demo

Target under USD 30 total. Light use with one secret and under 1 GB stored is estimated at USD 1-2 monthly depending on traffic, logs and versions. Alerts do not cap spending. AWS has a USD 5 budget. The separate [Azure budget](infra/budget/main.tf) is active outside the application pipeline. It alerts Owners at USD 4 and USD 5 of actual monthly spending. Attach dated AWS Cost Explorer and Azure Cost Analysis screenshots covering the project period and both alert configurations. Evidence pending. Demo video link pending.

## Cleanup

Obtain explicit approval, stop releases and preserve state backups. Export data before separately approved cleanup of versions and website assets. Review `terraform plan -destroy` in each stack and use `terraform destroy` only for approved resources with locking enabled. Retire AWS application resources before runtime roles and site-scoped grants before Azure hosting. Retire auth and identity when unused. Preserve bootstrap until remote states are migrated and verified. Account for secret recovery windows.
