#!/usr/bin/env bash
set -euo pipefail

instance_id=${1:?Usage: configure-web.sh INSTANCE_ID}
: "${ASSIGNMENT2_SSM_BUCKET:?Set the SSM transfer bucket first}"

assignment_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
evidence="$assignment_dir/evidence"
mkdir -p "$evidence"

export AWS_DEFAULT_REGION=us-east-1
export ANSIBLE_NOCOLOR=1

bash "$assignment_dir/scripts/wait-ssm.sh" "$instance_id"
cd "$assignment_dir/ansible"

ansible-inventory --graph | tee "$evidence/inventory-graph.txt"
grep -Fq -- "$instance_id" "$evidence/inventory-graph.txt"

ansible-playbook site.yml --limit "$instance_id" 2>&1 | tee "$evidence/idempotency-run1.txt"
ansible-playbook site.yml --limit "$instance_id" 2>&1 | tee "$evidence/idempotency-run2.txt"

grep -E "^${instance_id}[[:space:]]*:.*changed=0[[:space:]]+unreachable=0[[:space:]]+failed=0" \
  "$evidence/idempotency-run2.txt"
