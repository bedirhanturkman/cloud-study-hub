# Assignment verification • 13 December 2026

Scope follows the original instructor brief supplied by the operator. Completed means the stated criterion has evidence. Partially Verified identifies a limitation or timing exception. Pending requires another deliverable. Historical entries in [PROGRESS](PROGRESS.md) describe earlier releases.

## Evidence boundaries

**Operator browser test.** The operator confirmed HTTPS, Entra sign-in, dashboard, task creation, listing, editing, completion, progress, deletion, reload persistence and sign-out. PDF upload reached ready. Download opened successfully. Cancel preserved the file. After permanent deletion the test file stayed absent on refresh and the other file was visible at that point. This is user testimony, not an independent replay.

**Cloud telemetry.** The read-only sample from 12 December UTC through the 13 December review included 178 HTTP API requests, six 4xx responses and zero 5xx responses. Anonymous smoke tests also use this API. Stage access logging and detailed route metrics were off. CloudWatch recorded 141 API and three processor invocations with matching REPORT counts, zero Lambda errors and throttles, and zero matches for ERROR, Traceback, Exception or Timeout. Handled HTTP errors need not appear as Lambda errors. DynamoDB recorded 44 consumed write capacity units, not a count of tasks. The S3 upload notification targets the processor for ObjectCreated events. CloudTrail showed four successful GetSecretValue calls for the HMAC secret, three from the processor and one from the API. No secret content was retrieved by this review.

**Limits.** Two checks found zero current DynamoDB items and zero S3 upload versions or delete markers. A previous post-release check found one ready PDF and one upload. The final empty snapshot is consistent with cleanup but cannot establish who removed any object, which key was deleted, or continued preservation of the other file. No object access logs, CloudTrail data trail or DynamoDB stream were available for reconstruction. No user records were changed. The browser result and runtime secret reads support the signed download path. Without retained metadata there is no independent SHA-256 or HMAC recomputation or per-download trace. [Local tests](../backend/tests) cover ownership, tampering, exact keys, version batches, markers, partial failures and processor races. They do not prove live isolation between two users.

**Analytics.** Operator-reported Realtime counts were create_task 4, complete_task 6, upload_file 2, page_view 5 and user_engagement 4, total 21. All five counts match the [redacted GA4 screenshot](evidence/ga4-realtime.png). The [source](../frontend/src/main.jsx) and published bundle pass only event names in the three custom calls. No email, username, token, secret, filename, file contents or signed URL is explicitly attached. The source disables the initial automatic page view and Google signals. The observed page_view count does not identify its origin. Network payloads and automatic fields were not captured. Inspect collect requests locally, including page location, referrer, titles and event parameters. Do not export raw HAR files.

## Compliance

| Requirement | Status | Evidence or limitation |
| --- | --- | --- |
| Two public clouds | Completed | [Azure hosting](../infra/azure/site.tf) and [AWS application](../infra/aws/app.tf) |
| Cross-cloud communication | Completed | Azure-served browser application performed authenticated AWS CRUD and transfers |
| Browser UI | Completed | [React dashboard](../frontend/src/main.jsx) and live test |
| Backend API | Completed | [Python API](../backend/app.py), gateway traffic |
| Persistent database | Completed | DynamoDB write metrics and operator reload test |
| Non-HTTP function | Completed | Upload notification, processor invocations and ready status |
| Private object storage | Completed | All four S3 public access blocks, versioned uploads and signed downloads |
| Vault | Completed | Runtime role reads from Secrets Manager |
| No secrets in source or history | Partially Verified | Pattern and path scans found no matching credentials. Scans cannot prove absence. Historical Git identity metadata remains visible |
| Entra authentication | Completed | [MSAL](../frontend/src/auth.js), sign-in and sign-out |
| Backend JWT validation | Completed | Eight scoped routes, 401 for missing and invalid tokens, owner checks |
| GA4 | Completed | [Realtime report](evidence/ga4-realtime.png) and operator walkthrough |
| Custom events | Completed | Three observed event types |
| Terraform IaC | Completed | [Stacks](../infra) and [documented manual exceptions](../README.md#actions-and-manual-setup) |
| Remote state | Completed | [S3](../infra/aws/backend.tf) and [Blob](../infra/azure/backend.tf) |
| Locking | Completed | S3 lockfiles, Azure leases and successful locked plans |
| PR checks | Completed | [PR #5 checks](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49099592568) |
| PR Terraform plans | Completed | [Plan workflow](../.github/workflows/application-plan.yml) and PR #5 |
| Deploy on main merge | Completed | [#4](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49063290687) and [#5](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/49100797032) |
| GitHub OIDC | Completed | [Real runner](https://github.com/bedirhanturkman/cloud-study-hub/actions/runs/48971013754) |
| Budget alerts on both clouds | Completed | [AWS](evidence/aws-budget.png) verified recipient, actual 85/100% and forecast 100%. [Azure](evidence/azure-budget.png) actual 80/100%, explicit recipient and Owner confirmed by API. Both USD 5 monthly. Delivery not tested |
| Alerts before application provisioning | Partially Verified | AWS creation event on 12 December. Current Azure budget came after initial resources. Earlier coverage cannot be substantiated |
| Prefer free and low-idle services | Completed | Serverless runtime, static hosting and on-demand database. No NAT, cluster or VM |
| Total cost below USD 30 | Partially Verified | Current figures below target. Final billing and project attribution pending |
| Public repository | Completed | [GitHub](https://github.com/bedirhanturkman/cloud-study-hub) visibility checked through API |
| Diagram | Completed | [Architecture](../README.md#architecture) |
| Provider rationale | Completed | [Service choices](../README.md#architecture) |
| Deployment instructions | Completed | [Deployment](../README.md#deployment-and-remote-state) |
| Manual resources explained | Completed | [Manual setup](../README.md#actions-and-manual-setup) |
| Contributions | Completed | [Individual project and operator contributions](../README.md#contributions) confirmed by the author |
| Actual cost screenshots | Completed | [AWS](evidence/aws-cost.png) and [Azure](evidence/azure-cost.png). See [portal rounding and API readings](../README.md#billing-evidence) |
| Video link, maximum ten minutes | Completed | [English demo](https://youtu.be/0km4QN41mso) resolved without sign-in. YouTube duration metadata showed 9 min 27 sec |
| Video coverage of the instructor's requested segments | Partially Verified | The author confirmed recording and upload. The [outline](SUBMISSION.md) maps to the brief. Full playback, audio and segment coverage were not independently reviewed |
| Cleanup instructions | Completed | [Runbook](SUBMISSION.md#cleanup) |
| Destroy after demo when no longer needed | Pending | Requires retained evidence and separate authorization |
