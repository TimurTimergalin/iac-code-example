#!/bin/bash
# Install Flux into the current cluster. Does not commit anywhere.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
kubectl label crd gitrepositories.source.toolkit.fluxcd.io \
  kustomize.toolkit.fluxcd.io/name- \
  kustomize.toolkit.fluxcd.io/namespace- \
  --ignore-not-found
flux install
kubectl apply -f "$ROOT/flux/source.yaml"
