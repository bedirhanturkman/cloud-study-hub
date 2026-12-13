# Cloud Study Hub Progress

## 2026-12-13 — English demo submitted for final review

The author recorded and uploaded the [English demo](https://youtu.be/0km4QN41mso). The watch page resolved without sign-in, reported playable status and listed 9 minutes 27 seconds, within the ten-minute limit. This check did not review the full audiovisual content. It supersedes the earlier pending video entries.

The public repository, five redacted evidence files, individual contribution and original assignment checklist were reviewed for [PR #3](https://github.com/bedirhanturkman/cloud-study-hub/pull/3). Local tests passed 13/13, the production build succeeded and the production dependency audit reported zero vulnerabilities. The Azure budget timing exception remains documented. The live environment is retained pending separate cleanup authorization.

## 2026-12-13 — Submission evidence for draft PR #3

Added redacted [AWS costs](evidence/aws-cost.png), [AWS verification and alerts](evidence/aws-budget.png), [Azure costs](evidence/azure-cost.png) and [Azure alerts](evidence/azure-budget.png). Portal totals round to zero on AWS and below USD 0.01 on Azure. The earlier API snapshots were USD 0.001 and USD 0.000089672 respectively. These figures have different reporting scopes and may lag. Azure alert timing remains an exception.

The [GA4 screenshot](evidence/ga4-realtime.png) confirms all 21 events including 4 create_task, 6 complete_task and 2 upload_file. The author confirmed this is an individual project. The video link is still pending. Local checks passed 13 tests, frontend build and production dependency audit. AWS application, Azure application, Access and Budget validated and planned with no changes. No deployment or destructive operation was performed during evidence preparation.

## 2026-12-13 — Budget recipient update verified

The approved saved plan updated CloudStudyHub-Budget in place (0 added, 1 changed, 0 destroyed). Only contact_emails changed. The Azure API confirmed monthly USD 5, both enabled actual-cost thresholds at 80% and 100%, Owner retained and one matching explicit recipient per threshold. A locked follow-up plan returned no changes (exit 0). The process environment input and temporary plan were cleared. No production application changes. This verifies configuration, not actual delivery. Redact recipient details before sharing portal evidence.

See [secure deployment input](../README.md#budget-recipient-for-operator-sessions) and [cleanup](SUBMISSION.md#cleanup).

## 2026-12-13 — Budget recipient review before approval

The operator completed AWS budget email verification and confirmed Verified status and all three thresholds in the portal. This verifies the subscription, not delivery of a threshold alert.

Azure's live monthly USD 5 budget matched the original Terraform notifications. Actual 80% and 100% were enabled with Owner as the only contact role and no explicit emails or action groups. The operator has a direct subscription Owner assignment. The directory mail field was empty. Role-based delivery remains unverified.

Proposed only: retain Owner and add one explicit recipient to both thresholds through a sensitive session input (TF_VAR_budget_alert_email). The budget stack now requires this input for planning. Formatting and validation passed. The preview showed one in-place budget update, zero creates and zero destroys. No address or saved plan was written to the repository. No apply or production changes. A future apply would store the recipient in Azure and protected Terraform state.

## 2026-12-13 — Final user acceptance and submission review

The operator reported successful Entra sessions, dashboard, task CRUD, progress and persistence, PDF processing, download, canceled deletion and permanent deletion with a second file visible immediately afterward. Realtime showed 21 events including 4 create_task, 6 complete_task and 2 upload_file. A screenshot is held by the operator. Payload inspection remains separate.

See [verification](VERIFICATION.md) for the instructor checklist, telemetry and limits. Subsequent read-only inventory showed no table items, upload versions or markers. Earlier retention of the second file cannot be confirmed at this later snapshot. No user data or infrastructure was changed. AWS Budgets showed USD 0.001 and Azure USD 0.000089672. Cost Explorer daily estimates rounded to zero. Both monthly USD 5 alert configurations were checked. Historical Azure alert timing remains an exception.

The documentation branch incorporates main through PR #5. Local checks passed 13 tests, production build and production dependency audit. All four application, access and budget roots validated and planned with no changes after restoring the exact committed LF bytes of backend/app.py locally. Check line endings if a Windows checkout changes the ZIP digest. Prior Git author metadata includes a non-noreply email. No history was rewritten. [PR #3 checks](https://github.com/bedirhanturkman/cloud-study-hub/pull/3/checks) track the remote review.

Pending work includes sanitized billing evidence, contribution confirmation, a video under ten minutes, approved documentation merge and eventual authorized retirement. See [submission guide](SUBMISSION.md). Older status entries below reflect their original dates.

## 2026-12-13 — Permanent file deletion deployed

Post-release Terraform plans for AWS application, Azure application, Access and Azure Budget all returned no changes (exit 0).

[PR #5](https://github.com/bedirhanturkman/cloud-study-hub/pull/5) passed [all three checks](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49099592568) at 88a9f0f. The reviewed Access plan updated two runtime policies in place. Both allow version deletion on the upload key pattern. Only the API received bucket version listing with a matching prefix condition. Verified live policy statements and regional simulations. No CI or trust changes.

[Production run](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49100797032) on main 8a43576e05bd39d3d49c1a64dbe4ec90947253bd passed both infrastructure jobs and automatic publication with production review. AWS added the JWT DELETE route and updated two Lambda packages with the approved digest. All eight routes require access_as_user. Both functions are active with the existing secret reference. S3 encryption, versioning, public blocks and upload events remain enabled. Azure shared keys remain disabled.

HTTPS HTML, CSS and JS returned 200. The bundle contains Delete, the warning, production API, MSAL settings and GA4 events. DELETE preflight returned 204. Missing and invalid tokens returned 401 on random IDs. One upload and one ready PDF record remained. No authenticated deletion was attempted. Local tests passed 13/13 including two supplemental tests for batch boundaries and a processor race. CI ran the original 11. Exact-key isolation, partial failures, late uploads and ownership were tested locally. Verify cancel, download, confirmed removal and persistence after refresh on a disposable upload. Live cross-user isolation and GA4 Realtime still require user sessions.

AWS Budgets reported USD 0.001 and Azure Cost Management reported USD 0.000089672 month to date. Billing data can lag. Draft PR #3 remains open. Older entries below are historical.

## 2026-12-13 — Secure file deletion proposed, not deployed

The user confirmed production sign-in, dashboard, task creation/listing/deletion and PDF upload through ready status. Download, sign-out, task editing/completion, analytics and live deletion still need evidence.

DELETE /files/{id} uses the existing gateway JWT and delegated scope. An atomic DynamoDB condition checks the caller partition and reconstructed storage key. The deleting state blocks downloads and processor updates. Exact-key version and marker removal precedes conditional metadata deletion. Retry Delete after partial failures. An ObjectCreated event for a late presigned upload with missing or deleting metadata removes only that event version in the UUID namespace. This relies on event delivery. Monitor processor errors.

Local tests passed (11), production build passed and npm reported zero production vulnerabilities. The AWS application plan adds one route and updates both functions from the shared package. No destroys. The proposed API role needs version listing by scoped prefix and both functions need version deletion on upload paths only. No CI grant changes. Obtain separate approval for Access apply, merge and production. Test cancellation, ownership, successful deletion, refresh and download denial using disposable files after deployment.

## 2026-12-13 — Production live

[PR #4](https://github.com/bedirhanturkman/cloud-study-hub/pull/4) passed all three checks. Main commit 68df23766fecb150117965b3b598ef841dc4fc35 passed [reviewed production deployment](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49063290687). The exact 11 approved creates comprised one integration, seven routes, two invocation grants and one S3 notification. Both Lambda hashes stayed unchanged. AWS application now manages 25 resources. AWS, Azure, Access and Budget plans showed no changes afterward.

After checking for zero versions, the operator generated a 32-byte key in memory and wrote it directly to Secrets Manager. One AWSCURRENT version was verified. Both roles passed simulated secret reads. The initial gated publish was skipped, then [manual OIDC publication](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49063493551) succeeded with shared keys disabled. SITE_PUBLISH_ENABLED was enabled afterward.

### Current assignment evidence

| Area | Verified | Pending evidence |
| --- | --- | --- |
| CI/CD and IaC | PR plan, eight tests, build, audit, secret scan, reviewed main deployment | Review scope guard before future infrastructure updates |
| Azure React and Entra | HTTPS HTML, JS and CSS 200, redirect and MSAL settings | Sign in, dashboard, sign out |
| AWS HTTP API | Seven scoped JWT routes, CORS 204, absent and invalid credentials 401 | Authenticated browser requests from Azure |
| Lambda and DynamoDB | Two active functions, seven-day logs, active table | Create, edit, complete, reload and delete a task |
| Private files and vault | Anonymous S3 403, public block, AES256, versions, ObjectCreated trigger and initialized secret | Upload benign PDF/PNG/JPG, confirm processor invocation, ready status, signed metadata validation and matching download |
| Analytics | Production GA4 ID and three event names, no custom payload in source | Check collect requests for sensitive data and confirm create_task, complete_task and upload_file in Realtime |
| Costs and submission | USD 5 budgets on each cloud. AWS reported USD 0.00 and Azure USD 0.000031672 month to date, subject to lag | Dated billing and alert screenshots, demo video and final evidence review |

Draft PR #3 stays open. Reconcile its older deployment and assignment sections against this main-based record before review. Earlier entries below describe historical states.


## 2026-12-13 — Recovery prepared, no application apply

Access apply updated only the two supplemental CI policies. CloudWatch tag reads now target the exact two group ARNs and S3 tag reads target only the private upload bucket. IAM simulations allowed both groups but reported explicit deny for S3. A successful Terraform refresh alone does not establish that every S3 tag operation is allowed.

Both STANDARD groups matched the state IDs and regional ARNs, seven-day retention and expected absence of tags. A user-encrypted state backup was verified outside Git. A DNS interruption left our own untaint lock. After owner approval and matching its ID and local identity, Terraform released it. Both untaints succeeded without replacing resources. The refreshed AWS plan contains 13 creates and no updates or deletes. The PR and deployment jobs check the same exact address and action list.

Subscription Owner access returned no Azure budgets at subscription or any of three resource groups. No budget operations were found in the 30-day activity query. The cause is unconfirmed. The separate operator budget plan proposes one USD 5 monthly budget with actual 80% and 100% Owner notifications. No budget was applied. After initial 429 responses the month-to-date cost query returned USD 0.000031672. AWS Budgets reported USD 0 and EMAIL subscriptions for all three thresholds. Delivery is not confirmed. Billing data may lag.

## 2026-12-13 — Partial production deployment

PR #1 merged as a843372 after all checks passed on 8ed9fea. [Production run](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49060093417) received production approval. Azure succeeded. AWS passed the plan guard but apply failed. Eleven new managed addresses are in state in addition to the existing API. DynamoDB is active, the JWT authorizer exists and S3 has four public blocks, versioning and AES256. Both log groups exist with seven-day retention. The secret has zero versions. No Lambdas, routes or S3 notifications yet.

CloudTrail recorded logs:ListTagsForResource denials on both groups and s3:ListTagsForResource on the upload bucket. The refresh plan proposed 15 creates and two destroys due to tainted groups. Stopped without retry, state repair, permissions changes, key initialization or publication. Recovery requires scoped reads, verified preservation of both groups and a reviewed guard for exactly 13 remaining creates. AWS budget showed USD 0 against USD 5 with three alerts. Azure subscription budget list was empty. Total cost and live tests remain unverified.

## 2026-12-13 — PR #1 ready for owner merge approval

Run 49059521327 identified Terraform provider checksum failures during validation. Commit 8ed9fea added the signed Linux checksums for AWS, Archive and AzureRM without changing versions. The [final PR run](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49059781150) passed all three required checks. The [AWS plan](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49059781150/job/150908490972) reported 24 creates with no updates or deletes. The [Azure plan](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49059781150/job/150908490941) reported no changes. GitHub returned OPEN, MERGEABLE and CLEAN for [PR #1](https://github.com/bedirhanturkman/cloud-study-hub/pull/1). Only the plan environment was approved. Merge, production approval, deployment and publication remain pending.

## 2026-12-13 — Main protected, PR plans need investigation

GitHub recorded the plan environment approval by bedirhanturkman through its deployment API for run 49059060137. Both cloud jobs exited 1 without provider diagnostics. The checks job passed. The next run separates Terraform phases, reports only selected error codes and publishes only resource counts. No production approval or merge occurred.

Verified main protection through the GitHub API. A current PR is required with zero mandatory approving reviews. GitHub Actions checks, terraform (aws) and terraform (azure) are required, including for admins. Force pushes and deletion are disabled.

## 2026-12-13 — First GitHub Actions PR run

[PR #1](https://github.com/bedirhanturkman/cloud-study-hub/pull/1) targets main from feature/study-hub-release at 0306f2f. The [runner checks](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49059060137/job/150906067601) passed credential screening, backend tests, dependency audit and frontend build. The [AWS plan](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49059060137/job/150906200402) and [Azure plan](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49059060137/job/150906200691) reached the plan environment approval gate. No merge or deployment yet.

Proposed main ruleset pending owner approval: require a PR with zero approving reviews, require checks, terraform (aws) and terraform (azure) from GitHub Actions on an up-to-date branch, prohibit deletion and force pushes, no bypass. Keep environment review separate.

## 2026-12-13 — Access verified and application ready for PR

AWS, Azure and GitHub CLI sessions verified. The Access state contains all seven managed resources. A refresh plan reported no changes, so no second apply was needed. Both runtime roles have study-data and both CI roles have application-only and study-application-resources. The AWS application plan contains exactly the approved 24 create addresses with zero updates or deletes. The production API URL and GA4 measurement ID were set and read back. Automatic publication remains disabled.

Local checks passed with 8 backend tests, a Vite production build and zero production npm audit findings. The PR pipeline runs tests and security checks before the reviewer-gated cloud plans. Merge and production approval remain manual. HMAC initialization and first publication follow successful AWS deployment.

## 2026-12-13 — Release checks

The Access command session ended without a retrievable result. AWS CLI reported an expired operator login. Check remote state and refresh the plan before any retry. Do not reapply the saved plan blindly.

PR checks run backend tests, the frontend build, production dependency audit and credential/file checks without cloud permissions. Same-repository cloud plans require the plan environment. The initial production workflow accepts only the reviewed 24 AWS creates or no changes, with no Azure changes. Publication checks the exact API endpoint and GA4 ID format. At preflight neither production variable was present, SITE_PUBLISH_ENABLED was unset and main was unprotected. Keep publication disabled until AWS and HMAC initialization are verified.

## First deployment stage complete — remaining release not applied

Reviewed and applied only the three approved saved plans: auth 0/1/0, identity 3/0/3 (three Azure role assignments replaced), and AWS API shell 1/0/0. Graph returned both SPA redirect URLs, the original delegated scope and the original authorized client. Azure returned the production $web data grant and both CI state-container grants; operator Terraform could list both Azure state resources. No identities or federated credentials were replaced.

API ID rchuarhr1l, endpoint https://rchuarhr1l.execute-api.eu-north-1.amazonaws.com . AWS returned the actual Azure site and localhost origins. No routes deployed yet. Refreshed saved plans: access 7/0/0, AWS 24/0/0. The CI policy proposal addresses only this gateway and its children; the collection-level API creation grant was removed. The two runtime roles access only the application table, upload object prefix, HMAC secret and their own log streams. S3 invocation is scoped to the upload bucket/account and uploads/ prefix; JWT authorizer and all seven scoped routes are in the remaining AWS plan. Eight backend tests passed; Vite build passed with a chunk-size warning.

Release order: operator access apply; reviewed feature branch push and PR plan; merge to protected main with production reviewer approval for application Terraform; initialize the empty HMAC secret once using the operator in-memory procedure below; publish and test. Set production API_URL to the endpoint above. For the first release leave repository variable SITE_PUBLISH_ENABLED unset until secret initialization; publish manually once ready. Set it to true for later automated publication after successful infrastructure jobs. Local workflows now implement main PR plan (counts only; no fork credentials) and main push deploy. Protect main against direct pushes to enforce merge-only changes. Workflows have not been pushed or executed.

GA4: create a Cloud Study Hub property, add a Web stream for the HTTPS site, turn off unnecessary enhanced measurement (especially outbound click/download URL collection), and set production environment variable GA4_ID to the G- measurement ID before build. Do not add a second tag or API secret. After publication verify create_task, complete_task and upload_file in Realtime. See [Google's setup guide](https://support.google.com/analytics/answer/14183469).

## Azure hosting deployed; release approval pending

Only the saved two-create Azure hosting plan was applied. North Europe Standard LRS, shared keys disabled, static website enabled (index and error document index.html). Live origin: https://cshweb1jzpe9no.z16.web.core.windows.net . No frontend assets published. Both addresses are present in Azure application state; the Entra-authenticated state blob was observed leased/locked during apply.

Saved local review plans (add/change/destroy): auth 0/1/0 (keep localhost and add live origin); AWS 25/0/0 (includes API shell); access 7/0/0; identity 3/0/3 (replace only three Azure role assignments: narrow plan/production management from the resource group to the site account, and publishing to its $web container). No CI grant on bootstrap, identity or auth state. Plan and production keep their existing application state lock rights. AWS routes require the tenant v2 issuer, API client ID as audience and delegated access_as_user. Presigned POST and version-specific download are issued through authenticated user-owned records; private bucket ObjectCreated events on uploads/ invoke the processor. S3 CORS allows POST from the development and production origins; download uses browser navigation, not cross-origin fetch. Eight backend tests and production build passed again. No live AWS upload test yet.

Release sequence after explicit approval:

1. Apply auth and scoped RBAC plans as operator. Apply the saved API-shell-only plan (1 create already counted in the 25). This prevents granting wildcard API management while the generated API ID is unknown.
2. Set gateway_id in the operator access stack to the actual ID, replan access and the remaining AWS infrastructure, and review before proceeding. The saved full AWS plan becomes stale after shell creation. Apply access as operator; main-only, reviewer-protected application workflow runs the AWS deployment. Verify no unexpected changes in either application stack.
3. After the empty Secrets Manager resource exists, use an operator SDK session in eu-north-1, verify account and secret ARN, check DescribeSecret/ListSecretVersionIds, and stop if a version exists. Generate 32 random bytes using the OS CSPRNG in process memory and call PutSecretValue(SecretBinary=bytes) directly over TLS. Use a stable client request token derived from the secret ARN for this initialization, do not enable SDK debug logging, and verify AWSCURRENT via metadata only. Never pass key bytes via CLI, workflow outputs, files, Terraform or app settings. Runtime roles read only the application HMAC secret; CI does not initialize it.
4. Set production API_URL from the actual API output; GA4_ID optional. Review exactly the files staged before approved push. Dispatch [Publish frontend](../.github/workflows/publish-site.yml) on main after AWS/secret verification, then test real sign-in, upload/processing/download and two-user isolation. Enable deployment on push to protected main after this first release succeeds; retain production reviewer and OIDC restrictions. No Git push, credential initialization, application publish or other stack apply during preparation.

Post-apply Azure refresh plan exited 0 (No changes); final state blob lease was available/unlocked. No plan or state files are Git-tracked.

Light-demo budget remains roughly USD 1–2/month combined for one secret, low requests/logs and under 1 GB stored; not a spending cap.

## 2026-12-12 — Entra auth applied; application developed locally

Applied the reviewed four-create auth plan. Graph checks confirmed the single-tenant API and SPA, delegated access_as_user scope and SPA preauthorization, v2 tokens and no password credentials. Issuer: https://login.microsoftonline.com/[tenant]/v2.0 ; audience: [API client ID]. The encrypted S3 auth state exists; the lock was released and the follow-up plan reported no changes. Existing bootstrap and OIDC resources were not reapplied.

Installed official Node.js Lithium LTS 26.15.0 via WinGet after checking the MSI checksum against upstream. npm 11.21.3; a single node executable resolves on PATH.

Implemented the [Python API and S3 processor](../backend/app.py) and [English React dashboard](../frontend/src/main.jsx). Eight backend unit tests passed with mocked AWS services; the Vite production build succeeded. This is local evidence, not a production sign-in or end-to-end upload test. For development copy the [Vite settings](../frontend/.env.example) to .env.local and provide the API endpoint; GA4 is optional.

Application plans (create only, not applied): AWS 25, Azure 2. AWS plan currently allows the local development origin. The separate [operator access stack](../infra/access/main.tf) proposes two Lambda roles, their two data policies, two supplemental CI policies and one Azure Blob Data Reader assignment. The latter targets only the future website account, so create that account before applying the assignment. No new CI Graph or IAM administration grants.

Deployment sequence (each cloud change requires approval): create the Azure site, record its actual HTTPS origin, replan the SPA redirect and AWS CORS; provision runtime access and create the API shell as operator, then replan access with its actual gateway ID before CI manages routes. Review the AWS plan again. Initialize the HMAC secret value separately without logging it or putting it in Terraform state. Build with the real API URL and publish to the static website using Entra login. Finally smoke-test login, cross-user isolation, task completion, upload processing and authorized download. No application deployment, secret creation or Git push in this phase.

Budget estimate: around USD 1–2/month for light demo use (one secret, under 1 GB stored, low traffic/log volume); not a cap. Main fixed item: [Secrets Manager](https://aws.amazon.com/secrets-manager/pricing/); [Azure storage](https://azure.microsoft.com/en-us/pricing/details/storage/blobs/), AWS storage, requests, logs and egress are usage-based.

## Previous milestone: runner evidence confirmed; user auth planned

[GitHub run 48971013754](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/48971013754): success at commit 339ff3d; both plan and production verification jobs succeeded in a total of 81 seconds. GitHub approval history records bedirhanturkman approving both environments. No rerun needed. This verifies federation and metadata probes, not deployment.

Operator-only auth stack: encrypted locked S3 key auth/terraform.tfstate. AzureAD 3.10.0; fmt, init, validate and locked plan succeeded: 4 adds, zero changes/deletions. No apply. Two single-tenant registrations, API identifier URI and first-party SPA preauthorization for one delegated scope only. No client secrets, premium features or CI Graph grants. The tenant permits app creation by default but has restricted consent policies. Preauthorization avoids relying on blanket end-user consent; operator write authority remains untested until apply. Auth-only incremental cost estimate: approximately USD 0/month excluding small existing S3 backend usage.

Deployment order: (1) create the Azure static website shell independently and read its actual HTTPS origin; (2) pass that origin to the operator auth stack and review a fresh plan (localhost-only registration can be applied earlier); (3) configure AWS JWT authorizer with auth outputs, require access_as_user per route, and use the SPA origins for API/S3 CORS; (4) build and publish frontend assets using frontend_client_id, api_scope and the AWS API endpoint. Pass public outputs explicitly; CI does not read operator state. No endpoint is needed to register the SPA or provision the site shell.

Application contracts: [API and data model](../backend/api/README.md), [processor](../backend/file_processor/README.md), [MSAL browser module](../frontend/src/auth.js). Frontend dependency installation and live login are pending. WinGet reports OpenJS.NodeJS.LTS 26.15.0; no workstation update performed.

## OIDC connection test published, not run

GitHub confirmed main at commit 339ff3db7b9a0903d9b98941587f7ac9cf5d0283. Its only changed file is the manual OIDC test workflow. Actions lists it as active, with zero runs for the commit at verification time and no deployment workflow published. The owner will dispatch the first test in the browser and approve the plan and production environments.

Both live federations match the immutable environment subjects and provider-specific audiences. The owner reports all six GitHub variable entries configured. The manual main-only smoke workflow checks both identities and probes only application state metadata, accepting a missing state object before deployment. It has no checkout, Terraform, PR trigger, or cloud mutations. Keep environment reviewers enabled. During initial testing the local deployment workflow is manual-only; restore merge deployment separately after testing. Publish only the smoke workflow for the first test. Runner exchanges and backend probes remain unverified until both approved jobs succeed.

## Current milestone: OIDC identities deployed (2026-12-12)

GitHub confirmed reviewer bedirhanturkman, self-review permitted, no timer and admin bypass disabled for both environments. Plan has no branch restriction; production permits only the main branch, no tags. Microsoft.ManagedIdentity was registered. The dedicated Azure application state container was empty; bootstrap and identity state use separate S3 keys. The saved identity plan contained exactly 16 creates and was applied without changes or deletions. A fresh locked plan refreshed AWS and Azure and returned no changes. Identity state is encrypted with AES256; S3 version history confirms the lock was created and released. The AzureRM federated credential resource emitted deprecation warnings; review before the next major provider upgrade.

Next: configure the two environment-specific role/client identifiers and shared tenant/subscription variables. Test the plan environment on a reviewed same-repository PR, then test production using an identity-only main-branch workflow (no apply). Check caller identities without printing credentials or tokens. No Git push, application deployment, permanent credentials, or live GitHub token exchange was performed in this milestone.

## Identity stack: reviewed locally, not deployed

Operator-only identity state: S3 `identity/terraform.tfstate`, encrypted, native locking. Bootstrap state, lineage discrepancy and local backup are unchanged. No GitHub AWS OIDC provider was listed; Microsoft.ManagedIdentity was already registered. GitHub API confirmed owner ID 200201174, repo ID 1493688066 and creation on 2026-12-12. Exact immutable subjects use the plan and production environment names. Audience is provider-specific.

Terraform fmt, init, validate and locked plan succeeded: 16 creates, no changes or destroys. No apply, push or live workflow test. Five AWS objects: provider, two roles, two inline policies. Eleven Azure objects: two North Europe resource groups, two user-assigned identities, two federations, five RBAC assignments. Keep app identity/Graph administration and Lambda runtime role provisioning outside app CI. The deployment policy is an initial allowlist for named Lambda functions and the DynamoDB table; extend it under separate review when the API, log groups, secret and upload bucket are defined. No runtime roles are created here.

Before enabling federation, protect main and both GitHub environments. Restrict production to main (no tags), require trusted environment reviewers for cloud plans, and review the exact PR revision including workflows, Terraform, modules and provider locks before approval. Never approve a fork revision for cloud access; workflow conditions alone are not a security boundary. Configure environment variables AWS_ROLE_ARN and AZURE_CLIENT_ID separately per environment, and repository variables AZURE_TENANT_ID and AZURE_SUBSCRIPTION_ID. Protect workflow/identity changes with required reviews. No static credentials or saved public plan artifacts. The Azure application state container is exclusively for that stack: its Blob Data Contributor grants write/delete as well as lease access, including to the plan identity. Do not put other state or files there. Protect this environment accordingly.

## Current status: bootstrap migrated to S3

The verified stale migration lock was released with Terraform force-unlock from a separate initialized directory. The destination was empty before migration. Noninteractive migration succeeded; the bootstrap object is encrypted with AES256. Remote state lists ten managed resources and two data sources. All managed addresses and IDs match the local migration backup. **The lineage does not match** (backup serial 13, remote serial 1); keep the backup for recovery and do not force-push it. A locked refresh/plan returned exit code 0, no changes; the S3 lock object was absent afterwards. No IAM changes, apply or destroy were performed.

Application backend configurations were checked separately: AWS uses S3 native locking and the application/aws key; Azure uses Entra ID and the application/azure key in the private container. Application pipelines have not been run.

Next: design separate GitHub OIDC plan/deploy identities, restrict trust to this repository and approved contexts, scope state access to application keys only, and test same-repository PR planning before protected main deployment. No OIDC resources have been deployed.

## Latest finding: interrupted S3 migration

The earlier lock-ID mismatch was a false negative: the S3 migration lock ID matches the reported ID. The role has AdministratorAccess attached, no inline policies and no permissions boundary; the bucket has no bucket policy. For the exact lock ARN, DeleteObject simulates as explicitDeny without region context and in us-east-1, but allowed with aws:RequestedRegion=eu-north-1. The denial is at the Organizations layer; MatchedStatements was empty and SCP/parent enumeration was denied, so policy name, Sid and ownership are unknown. No live deletion was tested. In Stockholm the sampled Lambda, API Gateway, DynamoDB and S3 cleanup actions also simulate as allowed; OIDC trust and deployment remain untested. Keep the Stockholm S3 backend; no IAM exception or backend switch is indicated. No unlock or migration performed during this investigation.

## Current stage

Terraform bootstrap foundation is being prepared. No cloud application resources have been created by this repository yet, and Terraform `apply` has not been run.

## Confirmed completed before this session

- AWS account and Azure subscription were reportedly created by the project owner.
- Budget alerts were reportedly created in both cloud accounts.
- GitHub repository was created and initialized: `bedirhanturkman/cloud-study-hub`.
- The local repository is on `main` and tracks `origin/main`.
- Terraform, AWS CLI, Azure CLI, Python, Node.js, and Git are installed or discoverable on the workstation.

## Verified directly in this session

- Working tree was clean at inspection time.
- Remote URL is `https://github.com/bedirhanturkman/cloud-study-hub.git`.
- Current commit is `ac94792` (`Initial project setup`).
- The repository initially contained only `README.md`, `.gitignore`, and empty `infra/aws`, `infra/azure`, and `infra/bootstrap` directories.
- Node.js is `v23.8.0`, which is not an LTS release and must be replaced only with the owner's approval before frontend work.
- AWS CLI is `2.43.7`; Azure CLI is `2.94.1`; Python is `3.11.2`; Git is `2.48.1.windows.1`.
- AWS identity verification failed because no credentials were available to this process.
- Azure account verification failed because the Azure CLI profile was inaccessible to this process.
- Terraform was discoverable but could not be executed by the current sandbox due to access restrictions.
- With the authorized Terraform executable, `fmt -check` and `validate` succeeded.
- `terraform init` succeeded and generated the provider lock file with AWS `6.75.0`, AzureRM `4.81.0`, and Random `3.9.1`.
- A read-only plan resolved the AWS caller identity successfully as account `[account]`.
- The plan could not complete because the Azure CLI profile was inaccessible and the Azure provider did not return; the pending plan was stopped. No apply was run and no cloud resource was created.
- After dynamically setting `ARM_SUBSCRIPTION_ID` and `ARM_TENANT_ID` from Azure CLI, the full read-only plan completed successfully.
- Current bootstrap plan: 9 to add, 0 to change, 0 to destroy.
- Planned resources are one random suffix, five AWS S3 state-bucket resources, one Azure resource group, one Azure Storage Account, and one private Azure Blob container.
- The plan was not saved with `-out`, and no `apply` was run.
- Pre-apply RBAC verification found only subscription-level `Owner` for the signed-in user. Because `Owner` does not guarantee Blob data-plane access, the bootstrap configuration now explicitly adds `Storage Blob Data Contributor` on the state storage account and enables AzureRM `storage_use_azuread`.
- This changes the plan from 9 to 10 resources, so apply approval must be renewed after reviewing the updated plan.
- Updated plan completed with normal Terraform state locking (the `-lock=false` option was not used): 10 to add, 0 to change, 0 to destroy.
- Apply is paused pending explicit approval for the new `Storage Blob Data Contributor` role assignment.
- Bootstrap apply was started with the approved 10-resource plan. It created the AWS bucket and its four security subresources, the random suffix, and the Azure Resource Group. Azure Storage Account creation failed with `RequestDisallowedByAzure: locationineligible` for `westeurope`; no resources were deleted.
- The partial Terraform state was preserved. The state contains the seven successfully created managed resources plus both identity data sources; the Storage Account, RBAC assignment, and Blob container remain pending.
- To preserve the existing Resource Group and avoid recreation, the next plan will keep the Resource Group in `westeurope` and create only the Storage Account in `northeurope`, where the subscription location restriction will be rechecked.
- North Europe eligibility checks succeeded: the location is listed for the subscription, Microsoft.Storage is Registered, and no explicit location/storage restriction was found in the visible subscription policy assignment.
- The remaining three resources applied successfully after the region change. Total managed bootstrap resources: 10.
- Verified AWS state bucket controls: public access block, AES-256 encryption, versioning, and BucketOwnerEnforced ownership.
- Verified Azure state storage: North Europe, Standard LRS, HTTPS-only, TLS 1.2, shared keys disabled, and private `tfstate` container accessible with `az storage ... --auth-mode login`.
- Added remote backend configuration: bootstrap state uses AWS S3 key `bootstrap/terraform.tfstate` with `use_lockfile = true`; application backends use separate AWS and Azure state keys, with Azure `use_azuread_auth = true`.
- Bootstrap state migration is currently blocked by a stale S3 lock object left by the interrupted interactive migration. The target object `bootstrap/terraform.tfstate` does not exist, so no remote state was overwritten.
- No Terraform process is running. The local state remains present and was backed up to `infra/bootstrap/terraform.tfstate.migration-backup-20261212`, which is ignored by Git; source and backup sizes match at 25,287 bytes and the backup SHA-256 was verified without printing state contents.
- The supported `terraform init -migrate-state -force-copy -input=false -lock-timeout=30s` retry did not remove or overwrite anything; it stopped on the existing S3 lock. Lock ID: `575167f1-1d9c-39aa-e4f3-25eb87b45638`.
- Do not run `terraform force-unlock`, delete the `.tflock` object, or retry migration until the stale lock is explicitly reviewed and cleared through an approved procedure.
- Final migration precheck found no active Terraform process, zero GitHub Actions runs, matching local state/backup hashes, and no remote state object. However, the S3 lock JSON was readable and its ID did **not** match the approved ID `575167f1-1d9c-39aa-e4f3-25eb87b45638`. Per safety rules, `terraform force-unlock` and migration were not run; the lock remains untouched.

## Files added in this milestone

- `infra/bootstrap/versions.tf`: Terraform and provider constraints.
- `infra/bootstrap/providers.tf`: AWS and Azure provider configuration plus read-only identity data sources and outputs.
- `infra/bootstrap/variables.tf`: region and optional Azure identity inputs.
- `.gitignore`: additional Terraform, secret, and report exclusions while keeping provider lock files trackable.

## Bootstrap architecture decision

The bootstrap stack will provision separate private remote-state stores:

- AWS: versioned, encrypted private S3 bucket with native S3 locking where supported by the selected Terraform version.
- Azure: private Storage Account and Blob container for the Azure state backend, using Microsoft Entra ID authentication rather than storage account keys.

Bootstrap state may use local state only for the initial creation and must be migrated to a remote backend after the state stores exist. Application stacks will remain separate from bootstrap so application cleanup cannot remove the state backends prematurely.

## Pending prerequisites and decisions

- Restore or authorize access to the existing AWS CLI session for this VS Code process.
- Restore or authorize access to the existing Azure CLI profile for this VS Code process.
- Run Terraform with the installed executable outside the current sandbox restriction.
- Confirm provider permissions before creating IAM, OIDC, Microsoft Graph, or budget-related resources.
- Owner approval is required before changing the system-wide Node.js installation.
- Confirm the exact saved budget thresholds and AWS notification email verification in the portals.

## Next implementation milestone

After CLI identity access and Terraform execution are available:

1. Initialize and validate `infra/bootstrap`.
2. Add the AWS and Azure remote-state resources with unique names and low-cost settings.
3. Review a no-apply Terraform plan with the owner.
4. Apply only after explicit approval, then migrate each application stack to its remote backend.

## Current plan review

### Security settings

- AWS state bucket: public access block enabled, object ownership enforced, versioning enabled, and AES-256 server-side encryption enabled.
- Azure state storage: HTTPS-only traffic, TLS 1.2 minimum, nested public items disabled, shared access keys disabled, and private Blob container.
- Both state stores have `prevent_destroy` lifecycle protection so application cleanup cannot remove them accidentally.
- Azure backend access is intended to use Microsoft Entra ID rather than storage account keys.

### Cost expectation

The bootstrap resources are low-volume state storage only: one small S3 bucket and one Standard/LRS Azure Storage Account. There are no VMs, NAT gateways, databases, or always-on compute resources in this plan. Exact monthly cost depends on account free-tier eligibility, storage size, operations, and region; it should remain negligible for this assignment but must be checked against the live pricing calculators before apply.

## 2026-12-13 — Lambda package recovery after PR #2

The operator added ListVersionsByFunction to the two CI roles for the two study functions only. Both healthy functions were untainted after verifying an encrypted backup. The shared archive now specifies 0644 so that the Windows build matches both deployed Lambda packages without changing source or provider versions. SHA-256 on Windows and in AWS was 98204a3b7a0c6c893e83c898d47b3f419d80f81eb8f78622de29b537b1b55fc5.

The Windows plan returned no-op for both functions. The [release guard](../.github/check-release.sh) accepts no changes or the exact [11 AWS create actions](../.github/recovery-aws-resources.txt) for one integration, seven routes, two invocation permissions and one S3 notification. The Linux PR job prints the archive digest alongside the plan counts. Production deployment, HMAC initialization and site publication are still pending.

[PR #4](https://github.com/bedirhanturkman/cloud-study-hub/pull/4) at bd5315b passed [all three checks](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49062903994). The Linux digest matched Windows and both live functions. Both AWS plans reported 11 creates, zero updates and zero deletes. Azure, Access and Budget were unchanged. Eight tests passed, the build succeeded and the audit and credential checks passed. The waiting plan run for draft PR #3 was canceled to free the shared queue. The draft remains open.

## Historical assignment traceability status

All application, security, CI/CD, analytics, documentation, demo, cost, and cleanup criteria remain pending implementation and evidence. No cost screenshot, contribution claim, or demo video link has been fabricated.
