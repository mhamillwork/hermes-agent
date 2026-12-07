# Image verification: `nousresearch/hermes-agent:v0.23.3`

Verified on 2026-12-07 against Docker Hub and a local runtime smoke test.

## Verdict

**Good to use.** Official Nous Research release image, multi-arch, pulls cleanly, CLI reports `v0.23.3`, and `hermes doctor` reports no active security advisories.

## Identity

| Field | Value |
| --- | --- |
| Image | `nousresearch/hermes-agent:v0.23.3` |
| Manifest list digest | `sha256:3e9fe4c6ef36490f43aa0d0d80f9df64e9c92a576eee3042f1a97c8813c05355` |
| linux/amd64 digest | `sha256:41468459379a943cf0a25a55589e230d244bd9f95b83cff5eca789470c892fac` |
| linux/arm64 digest | `sha256:2b8806377f7ad0b56176a79800515fe6b4a6e545c26b45f4ef402afd4155d00c` |
| Publisher | `nousresearch` on Docker Hub |
| Upstream release | https://github.com/NousResearch/hermes-agent/releases/tag/v0.23.3 |
| Reported version | `Hermes Agent v0.23.3 (2026.9.24) · upstream caafe538` |
| Created | 2026-11-19T21:48:22Z |

## Checks performed

1. Pulled the multi-arch manifest and amd64 layers with `crane`.
2. Confirmed Docker Hub tag is active and authored by `nousresearch`.
3. Loaded the image into Docker and ran:
   - `hermes --help` (exit 0)
   - `hermes --version` → `Hermes Agent v0.23.3 ... upstream caafe538`
   - `hermes doctor` → no active security advisories; Python/runtime/tools healthy
4. Cross-checked known CVEs:
   - CVE-2026-140425 fixed before `0.22.7` → not applicable
   - CVE-2026-130164 fixed in `0.23.2` → this tag includes the fix

## Notes

- Helm chart `hermes-agent:1.30.0` defaults to AppVersion `v0.23.6`. This repo intentionally pins `v0.23.3` via `values.yaml`.
- Runtime warning observed: `install out of sync (pnpm: not installed or outdated)` inside the Docker-managed install. Doctor still passed; this is informational for the image's optional JS tooling rebuild path.
- Image entrypoint is `/opt/hermes/docker/entrypoint-dispatch.sh`. Prefer the default entrypoint (or `--init`) rather than overriding PID 1.
- Chart 1.30.0 image helper renders `repository:tag` only (no native digest field). Keep the digest above as the supply-chain pin reference.

## Re-verify

```bash
./scripts/verify-image.sh
```
