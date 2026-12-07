#!/usr/bin/env bash
# Download the real airgap image archive (not a Git LFS pointer).
set -euo pipefail

TAG="${TAG:-v0.23.3-image}"
BASE="https://github.com/mhamillwork/hermes-agent/releases/download/${TAG}"
OUT_DIR="${OUT_DIR:-.}"
FILE="${FILE:-hermes-agent-v0.23.3.amd64.docker.tar}"

mkdir -p "${OUT_DIR}"
cd "${OUT_DIR}"

echo "==> Fetching ${FILE} and SHA256SUMS from release ${TAG}"
curl -fL --progress-bar -o SHA256SUMS "${BASE}/SHA256SUMS"
curl -fL --progress-bar -o "${FILE}" "${BASE}/${FILE}"

echo "==> Size check"
ls -lh "${FILE}"
SIZE="$(stat -c%s "${FILE}")"
if [[ "${SIZE}" -lt 1000000 ]]; then
  echo "ERROR: ${FILE} is only ${SIZE} bytes — this looks like a truncated/pointer download." >&2
  head -5 "${FILE}" >&2 || true
  exit 1
fi

echo "==> Checksum"
# SHA256SUMS may list both archives; check only the file we fetched
grep " ${FILE}\$" SHA256SUMS | sha256sum -c -

echo "OK: ${OUT_DIR}/${FILE}"
echo "Load with: docker load -i ${OUT_DIR}/${FILE}"
