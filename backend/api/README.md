# Study API contract

All application routes require the HTTP API JWT authorizer, exact tenant v2 issuer, API client GUID audience and route scope access_as_user. Lambda uses validated requestContext.authorizer.jwt.claims.tid and oid, never an identity parameter. Optionally restrict azp to the registered SPA as defense in depth. Do not log headers, claims, signed URLs or tokens.

| Method | Route | Behavior |
|---|---|---|
| GET, POST | /tasks | Paginated list, create |
| PATCH, DELETE | /tasks/{id} | Edit/complete or delete existing owned task |
| POST | /files/uploads | Validate type and declared size; create pending record and short-lived presigned POST |
| GET | /files | Paginated metadata and processing status |
| GET | /files/{id}/download | For owned ready files, verify metadata HMAC and return short-lived GET for the exact S3 version |

Use one on-demand DynamoDB table. PK = USER#<tid>#<oid>; SK = TASK#<uuid> or FILE#<uuid>. Query by PK and SK prefix, no scans. Generate IDs server-side. Use conditional creates and require existence for updates/deletes; return 404 for missing or foreign objects. Store task title, due date, completion and timestamps; file records include private object key, display name, declared type, state, accepted version, size, digest and signature.

Use random server-selected S3 keys, never client paths. Restrict POST policy to exact key, allowed MIME type and content-length-range (1 byte to 10 MiB); sanitize filename for display/download. CORS allows only configured SPA origins and necessary methods/headers. Browser sends a bearer access token only to the API, never to S3.
