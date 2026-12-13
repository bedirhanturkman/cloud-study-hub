# Submission and retirement guide

## Evidence to capture

Use the project period starting 12 December 2026 through the final evidence date. Show dates, currency, scope type, actual total and service breakdown. Preserve small amounts and rounding. Identify credits or other workloads rather than attributing entire accounts to the app. Redact account and subscription IDs, usernames, email addresses, contacts and unrelated resources. Never include credentials, state, signed links or raw request logs.

1. **AWS cost.** Billing and Cost Management → Cost Explorer → Cost and usage. Set the date range and daily granularity. Choose Unblended cost, group by Service and show the total with the estimated flag. Compare credits and current AWS Budgets spend. Retain both if rounded differently.
2. **AWS alerts.** Billing and Cost Management → Budgets → select the project monthly USD 5 budget → Alerts. Capture amount, period, spend and thresholds for actual 85% and 100%, forecast 100%. Hide recipients.
3. **Azure cost.** Cost Management + Billing → Cost Management → Cost analysis. Select the correct subscription scope, actual cost and date range. Show accumulated cost and group by service. Capture an additional resource group view if needed to separate project costs.
4. **Azure alerts.** Under the same subscription choose Budgets → CloudStudyHub-Budget. Show USD 5 monthly, actual 80% and 100% and Owner role without personal contact data.
5. Review the GA4 screenshot for personal data. Attach sanitized images and replace README placeholders with relative links after checking them in the PR preview. Billing can lag. Budgets notify rather than stop services.

## Recording checklist

- Use a clean browser profile, hide bookmarks, notifications and autofill, and pre-authenticate cloud consoles. Prepare a tenant demo session. Pause capture when entering credentials or using MFA. Never show secrets, account menus, signed URLs, browser network details, state or full plans.
- Pre-open the diagram, app, aggregate DynamoDB metrics, S3 notification configuration, Lambda metrics, GA4 Realtime, relevant Terraform and workflow source, PR checks and successful main runs. Show Secrets Manager metadata only. Prepare the four sanitized cost images.
- Use a small synthetic PDF and neutral task title. Open GA4 ahead of time for reporting delay. Keep the existing sanitized evidence ready and label earlier screenshots accurately. Avoid triggering another deployment.
- Rehearse at 9 minutes 45 seconds. Check audio, redactions and viewer permissions before linking the recording.

| Time | Screen and demonstration |
| --- | --- |
| 00:00–01:00 | README diagram. Explain student use case, Azure static delivery, Entra, browser-to-AWS requests and low-idle services |
| 01:00–01:45 | Live app. Sign in safely and show dashboard |
| 01:45–03:00 | Create, edit, complete, reload and delete a task. Show progress and DynamoDB persistence |
| 03:00–04:15 | Upload a synthetic PDF. Show private S3, ObjectCreated notification, processor invocation, ready status and download. Demonstrate cancellation and delete only the disposable file |
| 04:15–05:00 | GA4 Realtime. Show create_task, complete_task and upload_file |
| 05:00–06:10 | Terraform source. Show separate stacks, S3 lockfile and Entra Blob backend, never actual state |
| 06:10–07:05 | PR checks. Show tests, build, dependency audit and AWS/Azure plan summaries |
| 07:05–08:05 | PR #5 merge and successful production run. Show environment approval, OIDC and automatic publication |
| 08:05–09:00 | Show IAM and vault metadata, SHA-256 and HMAC code, version-bound download and JWT ownership checks |
| 09:00–09:45 | Four billing images, USD 30 target, cleanup order and improvement opportunity such as privacy-safe per-route metrics |

## Cleanup

**Future procedure only.** After the demo, grading access and evidence retention are complete, obtain explicit approval. Never run this as part of a documentation PR.

1. Stop releases and user writes with approval. Check active jobs and locks. Export authorized data and retain encrypted, access-controlled state backups outside the storage being retired. Verify account, subscription, region and key for every stack. Use an independent operator session.
2. For each stack, initialize its existing backend and inspect `terraform plan -destroy -lock-timeout=60s` privately. Confirm the resource list and shared dependencies. Only after separate authorization run `terraform destroy -lock-timeout=60s` in that stack, rechecking the interactive plan. Stop on unexpected scope. Never disable locking.
3. Drain signed uploads and processor events. Inventory and remove only approved application object versions, delete markers and unfinished multipart uploads across all pages. Verify the application bucket is empty. Never point this procedure at state storage. Preserve the HMAC key until all required downloads finish.
4. Retire **aws** before **access** so Lambda roles still exist during teardown. Confirm API routes, event triggers, functions, bucket, table and logs are gone. Track the Secrets Manager seven-day recovery window. Do not force immediate deletion.
5. Remove authorized site assets and versions from the website container with Entra while grants remain. Retire **access** before deleting hosting. In **identity**, separately review a staged removal of only site and website-container role assignments first. Keep both resource groups, state grants and operator access. Do not destroy the entire identity stack while hosting remains.
6. Retire **azure**, then **auth** when sign-in is no longer required. Retire the remaining **identity** resources after dependent stacks. Verify the OIDC provider has no other consumers and resource groups contain no unrelated resources. Retain billing alerts through cleanup. Retire **budget** and the manual AWS budget only after cost review.
7. **Bootstrap last.** Confirm all dependent states are empty or safely migrated and backed up. Migrate bootstrap itself to an independent protected backend before removing its original storage. Verify lineage, resource addresses and IDs and a clean plan. Review a dedicated change for bootstrap prevent_destroy safeguards only with explicit approval. Inventory and retire obsolete state versions, markers, blobs and snapshots only after retention and recovery checks. Never remove active locks. Destroy bootstrap from the independent backend, then verify residual charges and retained backups.
