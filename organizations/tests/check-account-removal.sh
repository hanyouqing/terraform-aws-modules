#!/usr/bin/env bash
set -euo pipefail

# Terraform test cannot declare a lifecycle diagnostic in expect_failures.
if result=$(terraform -chdir=organizations test -no-color -test-directory=tests/protection 2>&1); then
  printf '%s\n' "$result"
  exit 1
fi

printf '%s\n' "$result"
[[ "$result" == *'run "seed_managed_account"... pass'* ]]
[[ "$result" == *'run "remove_managed_account"... fail'* ]]
[[ "$result" == *'Error: Instance cannot be destroyed'* ]]
[[ "$result" == *'aws_organizations_account.accounts["pilot"] has'* ]]
[[ "$result" == *'lifecycle.prevent_destroy set'* ]]
