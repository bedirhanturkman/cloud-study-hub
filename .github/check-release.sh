#!/usr/bin/env bash
set -euo pipefail
cloud=$1
plan=$2
terraform show -json "$plan" | jq -e --arg cloud "$cloud" --rawfile approved ../../.github/recovery-aws-resources.txt '
  [.resource_changes[]? | select(.mode == "managed" and .change.actions != ["no-op"])] as $changes |
  ($approved | split("\n") | map(select(length > 0)) | sort) as $expected |
  (.errored != true and .complete != false) and
  (($changes | length == 0) or
   ($cloud == "aws" and ($expected | unique | length == 11) and
    ($changes | length == 11) and ($changes | all(.change.actions == ["create"])) and
    ([$changes[].address] | sort) == $expected))
' >/dev/null || { echo "Plan outside approved recovery scope"; exit 1; }
