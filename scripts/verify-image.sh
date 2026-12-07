#!/usr/bin/env bash
# Re-verify the pinned Hermes Agent image.
set -euo pipefail

IMAGE="${IMAGE:-nousresearch/hermes-agent:v0.23.3}"
EXPECTED_DIGEST="${EXPECTED_DIGEST:-sha256:3e9fe4c6ef36490f43aa0d0d80f9df64e9c92a576eee3042f1a97c8813c05355}"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "missing required tool: $1" >&2
    exit 1
  }
}

need crane
need docker
need python3

echo "==> Resolving digest for ${IMAGE}"
DIGEST="$(crane digest "${IMAGE}")"
echo "    digest: ${DIGEST}"
if [[ "${DIGEST}" != "${EXPECTED_DIGEST}" ]]; then
  echo "DIGEST MISMATCH: expected ${EXPECTED_DIGEST}" >&2
  exit 1
fi

echo "==> Manifest platforms"
MANIFEST_JSON="$(crane manifest "${IMAGE}")"
python3 -c "import json,sys; m=json.load(sys.stdin); [print(f\"  - {i['platform']['os']}/{i['platform']['architecture']}\") for i in m.get('manifests', [])]" <<<"${MANIFEST_JSON}"

echo "==> Pulling / ensuring local image"
docker pull "${IMAGE}" >/dev/null

echo "==> Version"
docker run --rm --init --entrypoint hermes "${IMAGE}" --version

echo "==> Doctor (non-interactive smoke)"
set +e
DOCTOR_OUT="$(docker run --rm --init \
  -e HERMES_HOME=/tmp/hermes \
  -e HOME=/tmp \
  --entrypoint hermes \
  "${IMAGE}" doctor 2>&1)"
DOCTOR_RC=$?
set -e
printf '%s\n' "${DOCTOR_OUT}"
if ! grep -q 'No active security advisories' <<<"${DOCTOR_OUT}"; then
  echo "Doctor did not confirm clean security advisories" >&2
  exit 1
fi
if ! grep -q 'Python 3\.' <<<"${DOCTOR_OUT}"; then
  echo "Doctor did not confirm a healthy Python runtime" >&2
  exit 1
fi
# hermes doctor exits 1 when .env / API keys are unset; that is expected for a pin check.
echo "    doctor exit=${DOCTOR_RC} (non-zero is OK without provider credentials)"

echo "OK: ${IMAGE} matches ${EXPECTED_DIGEST}"
