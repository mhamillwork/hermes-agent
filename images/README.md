# Offline image transfer

These archives are the pinned Hermes Agent image for isolated / air-gapped networks.

| File | Contents | Typical use |
| --- | --- | --- |
| `hermes-agent-v0.23.3.oci.tar` | Multi-arch OCI (`amd64` + `arm64`) | Import into an internal registry with `crane` / `skopeo` |
| `hermes-agent-v0.23.3.amd64.docker.tar` | linux/amd64 Docker archive | `docker load` on amd64 hosts |
| `SHA256SUMS` | Checksums | Verify after copy |

Image pin: `nousresearch/hermes-agent:v0.23.3`  
Digest: `sha256:3e9fe4c6ef36490f43aa0d0d80f9df64e9c92a576eee3042f1a97c8813c05355`

## Prefer the GitHub Release download

Git LFS files in this repo are **pointers** (~130 bytes) unless you run `git lfs pull`.
Loading a pointer with `docker load` fails with **`unexpected EOF`**.

Download the real ~1.1GB archives from the release (not the raw GitHub file view):

https://github.com/mhamillwork/hermes-agent/releases/tag/v0.23.3-image

```bash
curl -L -o hermes-agent-v0.23.3.amd64.docker.tar \
  https://github.com/mhamillwork/hermes-agent/releases/download/v0.23.3-image/hermes-agent-v0.23.3.amd64.docker.tar
curl -L -o SHA256SUMS \
  https://github.com/mhamillwork/hermes-agent/releases/download/v0.23.3-image/SHA256SUMS
sha256sum -c SHA256SUMS
```

Or, from a git clone with LFS:

```bash
git lfs install
git lfs pull
# file must be ~1.1G, NOT ~130 bytes
ls -lh images/*.tar
```

If `ls -lh` shows ~130B and `head` starts with `version https://git-lfs.github.com/spec/v1`, you still have a pointer — do not `docker load` it.

## Verify after transfer

```bash
sha256sum -c SHA256SUMS
# expected sizes:
#   hermes-agent-v0.23.3.amd64.docker.tar  1148464640 bytes
#   hermes-agent-v0.23.3.oci.tar           1148450304 bytes
```

## Load on an amd64 Docker host

```bash
docker load -i hermes-agent-v0.23.3.amd64.docker.tar
docker image tag nousresearch/hermes-agent:v0.23.3 <internal-registry>/hermes-agent:v0.23.3
docker push <internal-registry>/hermes-agent:v0.23.3
```

## Push multi-arch to an internal registry

```bash
crane push hermes-agent-v0.23.3.oci.tar <internal-registry>/hermes-agent:v0.23.3
# or
skopeo copy oci-archive:hermes-agent-v0.23.3.oci.tar docker://<internal-registry>/hermes-agent:v0.23.3
```

Then point Helm at the internal registry, for example:

```yaml
image:
  repository: <internal-registry>/hermes-agent
  tag: v0.23.3
```
