# Cloud Study Hub

[Live dashboard](https://cshweb1jzpe9no.z16.web.core.windows.net/) · [Verification checklist](docs/VERIFICATION.md) · [Demo and cleanup guide](docs/SUBMISSION.md) · [Release history](docs/PROGRESS.md)

Students sign in with a tenant Microsoft account to organize study tasks and keep private study files. Create, edit, complete and delete tasks, track progress, or upload a PDF, PNG or JPEG up to 10 MiB. Files show processing status before download.

**Demo video — Pending recording and link.**

**Actual cost evidence — Pending dated AWS and Azure screenshots.**

## Architecture

```mermaid
flowchart LR
  Site["Azure Storage static website"] -->|HTTPS| UI["Browser · React + Vite"]
  UI <-->|MSAL · code with PKCE| Entra["Microsoft Entra ID"]
  UI -->|Bearer token| API["AWS HTTP API · JWT authorizer"]
  API --> App["Python API Lambda"]
  App <--> DB["DynamoDB"]
  UI <-->|Signed POST and versioned GET| Files["Private versioned S3"]
  Files -->|ObjectCreated| Worker["Processor Lambda"]
  Worker --> DB
  Worker -->|Read version| Files
  App -->|Purge versions| Files
  App --> Vault["Secrets Manager"]
  Worker --> Vault
  App --> CW["CloudWatch Logs"]
  Worker --> CW
  UI -->|Custom events| GA["GA4"]
```

Azure North Europe provides inexpensive static HTTPS hosting, while Entra supplies tenant sign-in without a custom password service. AWS Stockholm combines an HTTP API, Python 3.12 Lambda, on-demand DynamoDB and private S3 with an upload event trigger. The browser runs the Azure-hosted client and calls AWS directly across origins. No VM, NAT gateway or cluster is required. GA4 provides analytics only.

## Identity, data and files

- [MSAL Browser](frontend/src/auth.js) obtains a delegated access token using authorization code with PKCE. The SPA has no client secret. [Entra registrations](infra/auth/main.tf) cover localhost and the production site. The [gateway](infra/aws/app.tf) checks the tenant v2 issuer, API client ID audience and delegated scope. The [API](backend/app.py) requires `access_as_user` and builds the partition key from validated tenant and object IDs.
- GET and POST on `/tasks`, plus PATCH and DELETE on `/tasks/{id}`, operate on task records. GET `/files` lists metadata. Task and file sort keys have separate prefixes under the same user partition. Lists use cursor pagination.
- POST `/files/uploads` creates pending metadata and a five-minute presigned POST with a fixed key, content type and size. S3 blocks public access, encrypts objects and retains versions. The processor reads the event version, checks size, MIME and file signature, computes SHA-256 and signs identifying metadata with HMAC-SHA-256. Only a pending record can transition to ready or rejected.
- GET `/files/{id}/download` checks ownership, ready status and the metadata MAC using the recorded Secrets Manager key version. The two-minute download URL targets the verified version. The API does not rehash downloaded bytes. Both functions use runtime IAM. Only the secret reference is configured.
- **Deletion is permanent.** Cancel leaves the file intact. DELETE `/files/{id}` conditionally marks the caller's exact key as deleting, blocks downloads, purges matching versions and markers, then removes metadata. Retry Delete after an interrupted cleanup. A late signed upload relies on event delivery to remove its orphaned version. Investigate processor failures before assuming all objects are gone.

## Analytics and validation

[React](frontend/src/main.jsx) emits `create_task`, `complete_task` and `upload_file` after successful actions. Upload measures transfer, not processing. The custom calls pass no task titles, filenames, identities, credentials or URLs. Review actual network payloads separately, including automatically collected page context.

The operator verified Microsoft sign-in and sign-out, task CRUD and persistence, PDF processing and download, cancellation and permanent deletion in production. [Evidence and limitations](docs/VERIFICATION.md) distinguish user observations, cloud telemetry and local tests.

### Local checks

Use Python 3.12 in an isolated environment, Node.js matching the [workflow](.github/workflows/application-plan.yml), Terraform 1.10 or later within the configured constraints, AWS CLI, Azure CLI and GitHub CLI. From the repository root:

```sh
python -m pip install -r backend/requirements-dev.txt
python -m pytest -q backend/tests
cd frontend
npm ci
npm audit --omit=dev --audit-level=high
npm run build
```

For local UI development copy [the example](frontend/.env.example) to an ignored `.env.local`, set VITE_API_URL to the approved API origin, leave analytics blank for local tests, then run `npm run dev` on localhost port 5173. A production API connection operates on real data.

## Deployment and remote state

This repository targets a specific tenant, subscription, AWS account, GitHub repository and generated resource names. A new deployment needs its own identifiers, globally unique storage names, environment subjects and reviewed policy scopes. The current release guard intentionally rejects an initial full build.

1. Confirm short-lived operator sessions, account IDs, budget alerts and provider registrations. Set ARM_SUBSCRIPTION_ID from the active subscription. Use a reviewed operator session for IAM, Azure roles and directory operations. Never grant directory administration to CI.
2. For a **new** environment only, start [bootstrap](infra/bootstrap) with local state before configuring its own S3 backend. Protect and back up local state, verify the target is empty and migrate with `terraform init -migrate-state`. Compare resource IDs, verify remote locking and re-plan. Existing installations initialize the configured backend directly. Never overwrite an existing state. Keep provider lock files.
3. Encrypted S3 with native lockfiles holds bootstrap, identity, auth, access, budget and AWS application state under separate keys. Azure application state uses an Entra-authenticated Blob lease at `application/azure/terraform.tfstate`. CI is scoped to application states. Keep saved plans, local backups and state outside Git.
4. In each stack directory use the commands below. Review all addresses and actions privately. Only an authorized operator applies an approved saved operator plan with `terraform apply <reviewed-plan>`. Application deployments use Actions.

```sh
terraform init -input=false -lockfile=readonly
terraform fmt -check
terraform validate
terraform plan -input=false -lock-timeout=60s -out=.terraform/review.tfplan
```

5. Configure the [Azure budget](infra/budget) after bootstrap and before applications. Establish [identity](infra/identity) groups, OIDC roles and managed identities before site deployment. Stage account and container grants only once those scopes exist. Create [auth](infra/auth) initially with localhost and null production origin. Provision [Azure hosting](infra/azure), then use its exact HTTPS origin for the SPA redirect and AWS CORS. Keep the trailing slash on the redirect only.
6. Provision the [HTTP API](infra/aws) shell first to obtain its ID. Scope [access](infra/access) policies to that API and the application resources. Supply issuer and audience from auth, verify runtime roles and configure application variables. Review the exact first-deploy resource list in a separate change before running a new environment. The current [guard](.github/check-release.sh) accepts no changes or the reviewed deletion route and two pinned code updates.
7. After the first AWS deployment, initialize an **empty** HMAC secret once. Verify account, ARN and absence of versions. Generate 32 cryptographically random bytes in memory and send SecretBinary directly via the SDK with debug logging disabled. Verify AWSCURRENT using metadata only. Existing installations must skip initialization. Never send key material through Terraform, shell arguments, logs or GitHub.
8. Keep publication disabled until the API and secret are ready. Run [site publication](.github/workflows/publish-site.yml) with production review, check HTTPS and CORS, then enable SITE_PUBLISH_ENABLED for subsequent approved releases. Azure publication uses Entra, with shared keys disabled.

### Actions and manual setup

- Configure GitHub plan and production environments with required reviewers, no admin bypass and production restricted to main. Set AWS_ROLE_ARN and AZURE_CLIENT_ID per environment, AZURE_TENANT_ID and AZURE_SUBSCRIPTION_ID at repository level, API_URL and GA4_ID in production, and SITE_PUBLISH_ENABLED at repository level. These identifiers are not credentials. Protect main with `checks`, `terraform (aws)` and `terraform (azure)`.
- The [PR workflow](.github/workflows/application-plan.yml) checks tracked files, credentials, tests, audit, build, formatting, validation and plans. Fork PRs have no cloud jobs. Review trusted changes before granting plan access. [Main deployment](.github/workflows/application-deploy.yml) uses OIDC, reviewed production jobs, saved plans and the release guard. Successful infrastructure jobs gate frontend publication. [OIDC connection test](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/48971013754).
- Manual prerequisites include account and subscription enrollment, operator authentication, AWS budget and notification contacts, GitHub rules and variables, GA4 property and web stream. These are account, governance or analytics controls outside the application stacks. HMAC initialization keeps key bytes out of state. Application infrastructure and the Azure subscription budget are Terraform-managed. The Azure budget was added after initial provisioning, a timing exception to the assignment.

| Change | PR checks | Main deployment |
| --- | --- | --- |
| [#4 infrastructure recovery](https://github.com/bedirhanturkman/cloud-study-hub/pull/4) | [11 creates](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49062903994) | [AWS and Azure](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49063290687) · [first site publication](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49063493551) |
| [#5 secure deletion](https://github.com/bedirhanturkman/cloud-study-hub/pull/5) | [1 create and 2 updates](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49099592568) | [Infrastructure and automatic publication](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49100797032) |

## Costs and contribution

Target below USD 30 for the project. Light use with one secret, under 1 GB stored and low traffic is estimated at USD 1–2 per month. Versions, logs, requests and transfer affect the bill. Both monthly budgets are USD 5. Alerts do not stop spending. On 13 December 2026 AWS Budgets reported USD 0.001 and Azure Cost Management USD 0.000089672 month to date. These account-level snapshots can lag. See [billing evidence instructions](docs/SUBMISSION.md).

**Contributions.** Repository owner @bedirhanturkman configured GitHub environments and variables, set up GA4, reviewed deployments and performed live user and analytics tests. Implementation, infrastructure, testing and documentation were developed with AI assistance. Confirm team membership and any additional contributions before submission.

## Cleanup after assessment

Retain evidence and obtain approval before destructive work. Freeze releases, preserve encrypted backups, remove versioned application data and retire application infrastructure before identities. Follow the [dependency-aware cleanup plan](docs/SUBMISSION.md#cleanup). Migrate and verify state before retiring bootstrap last.
