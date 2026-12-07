#!/bin/sh
set -eu

# helm-unittest 0.3.1 treats schema rejection as a runner error. Test that
# boundary through Helm itself, retaining the failure as the expected result.
if output=$(helm template secobserve charts --set secobserve.replicaCount=2 2>&1); then
  printf '%s\n' 'FAIL: multiple single-mode queue consumers were accepted'
  exit 1
fi
case "$output" in
  *"replicaCount: Must be less than or equal to 1"*)
    printf '%s\n' 'PASS: multiple single-mode queue consumers are rejected'
    ;;
  *)
    printf '%s\n' "$output"
    exit 1
    ;;
esac
