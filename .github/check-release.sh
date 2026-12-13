#!/usr/bin/env bash
set -euo pipefail
cloud=$1
plan=$2
terraform show -json "$plan" | jq -e --arg cloud "$cloud" '
  def route:
    .address == "aws_apigatewayv2_route.app[\"DELETE /files/{id}\"]" and
    .change.actions == ["create"] and
    (.change.after | .api_id == "rchuarhr1l" and .route_key == "DELETE /files/{id}" and
      .authorization_type == "JWT" and .authorization_scopes == ["access_as_user"] and
      .authorizer_id == "8h7c5r" and .target == "integrations/y631a0o");
  def code:
    (.address == "aws_lambda_function.app[\"api\"]" or
     .address == "aws_lambda_function.app[\"file-processor\"]") and
    (.change | .actions == ["update"] and
      .after.source_code_hash == "Jq+H2a9dHiqSAIye1i7yMLdnvNAaO6W0zRLQtVGEe80=" and
      .before.source_code_hash != .after.source_code_hash and
      (.before | type == "object") and (.after | type == "object") and
      ((.before | del(.source_code_hash,.last_modified)) == (.after | del(.source_code_hash,.last_modified))) and
      ([.after_unknown | del(.last_modified) | .. | select(. == true)] | length == 0));
  [.resource_changes[]? | select(.mode == "managed" and .change.actions != ["no-op"])] as $changes |
  (.errored != true and .complete != false) and
  (($changes | length == 0) or
   ($cloud == "aws" and ($changes | length == 3) and
    ([$changes[].address] | unique | length == 3) and
    ($changes | all(route or code))))
' >/dev/null || { echo "Plan outside file deletion release scope"; exit 1; }
