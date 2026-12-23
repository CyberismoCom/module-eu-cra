#!/usr/bin/env bash
# Test of the test runners.
#
# Run from the project root:
#
#     tests/unknown-case-names.sh
#
# A test runner that gets the name of a case that does not exist must fail. It
# must not report "0 passed, 0 failed" and exit with 0, because a typing error
# in the name would then look like a passed test.
#
# The test passes when it prints "PASS" and exits with 0.

set -uo pipefail

failed=0
for runner in tests/run-report-scenarios.mjs tests/run-workspace-scenarios.mjs; do
  output="$(node "$runner" no-such-case 2>&1)"
  status=$?
  if [ "$status" -eq 0 ]; then
    echo "FAIL: $runner exits with 0 for an unknown case"
    failed=1
  fi
  case "$output" in
    *"Unknown test case: no-such-case"*) ;;
    *) echo "FAIL: $runner does not name the unknown case"; failed=1 ;;
  esac
done

[ "$failed" -eq 0 ] && echo "PASS"
exit "$failed"
