#!/usr/bin/env bash
set -euo pipefail

lab_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

kind create cluster \
  --name lab7 \
  --config "$lab_dir/kind-cluster.yaml" \
  --wait 5m

kubectl --context kind-lab7 wait \
  --for=condition=Ready nodes --all --timeout=120s
