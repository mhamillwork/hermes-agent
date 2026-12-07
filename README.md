# hermes-agent

Pinned Kubernetes deploy for [Hermes Agent](https://github.com/NousResearch/hermes-agent) using:

- Helm chart: `hermes-agent` **1.30.0** (`oci://ghcr.io/jyje/hermes-agent-helm/hermes-agent`)
- Container image: `nousresearch/hermes-agent` **v0.23.3**

## Image pin

| Item | Value |
| --- | --- |
| Image | `nousresearch/hermes-agent:v0.23.3` |
| Digest | `sha256:3e9fe4c6ef36490f43aa0d0d80f9df64e9c92a576eee3042f1a97c8813c05355` |
| Architectures | `linux/amd64`, `linux/arm64` |
| Upstream | [v0.23.3 release](https://github.com/NousResearch/hermes-agent/releases/tag/v0.23.3) |

Verification notes: [`docs/IMAGE_VERIFICATION.md`](docs/IMAGE_VERIFICATION.md)

Chart `1.30.0` defaults to AppVersion `v0.23.6`; this repo overrides to **v0.23.3** in [`values.yaml`](values.yaml).

## Install

```bash
# optional: re-check the image digest + hermes doctor
./scripts/verify-image.sh

# deploy (pass a provider key as needed)
export OPENAI_API_KEY='sk-...'
./scripts/install.sh --wait
```

Or directly:

```bash
helm upgrade --install hermes-agent \
  oci://ghcr.io/jyje/hermes-agent-helm/hermes-agent \
  --version 1.30.0 \
  --namespace hermes-agent --create-namespace \
  --values values.yaml \
  --set-string env.OPENAI_API_KEY='sk-...' \
  --wait
```

## Offline / isolated network

**Do not `docker load` a Git LFS pointer** — that produces `unexpected EOF`.
Download the real archives from the release:

https://github.com/mhamillwork/hermes-agent/releases/tag/v0.23.3-image

- `hermes-agent-v0.23.3.amd64.docker.tar` (~1.1GB) → `docker load`
- `hermes-agent-v0.23.3.oci.tar` (~1.1GB) → multi-arch registry import

Before loading, confirm size is ~1.1G (not ~130B) and run `sha256sum -c SHA256SUMS`.
Details: [`images/README.md`](images/README.md).

## Layout

```
image-pin.json             # machine-readable chart/image pin + digests
images/                   # portable image archives (Git LFS) for air-gapped import
values.yaml                 # image pin + deploy overrides
docs/IMAGE_VERIFICATION.md  # pull/verify evidence for v0.23.3
scripts/verify-image.sh     # digest + doctor re-check
scripts/install.sh          # helm upgrade --install helper
```
