#!/usr/bin/env bash
# Install/upgrade Hermes Agent with chart 1.30.0 and the pinned v0.23.3 image.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RELEASE="${RELEASE:-hermes-agent}"
NAMESPACE="${NAMESPACE:-hermes-agent}"
CHART_VERSION="${CHART_VERSION:-1.30.0}"
VALUES_FILE="${VALUES_FILE:-${ROOT}/values.yaml}"

extra_args=()
if [[ -n "${OPENAI_API_KEY:-}" ]]; then
  extra_args+=(--set-string "env.OPENAI_API_KEY=${OPENAI_API_KEY}")
fi

helm upgrade --install "${RELEASE}" \
  oci://ghcr.io/jyje/hermes-agent-helm/hermes-agent \
  --version "${CHART_VERSION}" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  --values "${VALUES_FILE}" \
  "${extra_args[@]}" \
  "$@"
