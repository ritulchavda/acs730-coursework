#!/usr/bin/env bash

set -uo pipefail

export KUBECONFIG=/home/ec2-user/.kube/config
export PATH=/usr/local/bin:/usr/bin:/bin:$HOME/bin:$HOME/.local/bin

HEALTH=0

NODE_IP=$(kubectl --request-timeout=5s get node lab7-worker \
  -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}') || NODE_IP=""

if [ -n "$NODE_IP" ] &&
   curl -fsS --max-time 5 \
   "http://${NODE_IP}:30080/healthz" |
   python3 -c 'import json,sys; sys.exit(json.load(sys.stdin).get("status") != "ok")'
then
  HEALTH=1
fi

echo "ApplicationHealthy=${HEALTH}"

if [ "${1:-}" = "--check-only" ]; then
  exit "$((1-HEALTH))"
fi

aws cloudwatch put-metric-data \
  --region us-east-1 \
  --namespace "ACS730/Application" \
  --metric-name "ApplicationHealthy" \
  --dimensions Application=acs730-web \
  --value "$HEALTH" \
  --unit Count \
  --storage-resolution 60
