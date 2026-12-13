#!/usr/bin/env bash
set -euo pipefail
umask 077
log=$(mktemp "$RUNNER_TEMP/terraform.XXXXXXXX")
trap 'rm -f "$log"' EXIT

# Only emit known diagnostic codes and operation names, never raw provider output.
operation=$1
shift
if ! terraform "$operation" -no-color "$@" >"$log" 2>&1; then
  echo "::error::Terraform $operation failed"
  grep -Eio 'AccessDenied(Exception)?|Authorization(Failed|PermissionMismatch)|AADSTS[0-9]+|InvalidIdentityToken|No valid credential sources|Error acquiring the state lock|Failed to get existing workspaces|Failed to install provider|checksum|Inconsistent dependency lock file|Unsupported Terraform Core version|Invalid provider configuration|Error building authorizer|storage: service returned error|StatusCode: [0-9]+|[a-z]+:[A-Za-z]+(Bucket|Object|Table|Function|Role)|ListObjectsV2|AssumeRoleWithWebIdentity|GetApi|GetBlobProperties|LeaseBlob|ListBlobs|HeadObject|GetObject|PutObject|DeleteObject|RequestTimeout|ResourceNotFoundException' "$log" | sort -u || true
  exit 1
fi
