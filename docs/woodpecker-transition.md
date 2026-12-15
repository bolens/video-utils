# Woodpecker compatibility checks

[Documentation](README.md)

Woodpecker owns pull-request and main validation. The protected workflow
[`.woodpecker/woodpecker.yml`](../.woodpecker/woodpecker.yml) runs the locked Linux
`devenv test`, explicit Python 3.11 and 3.15 compatibility steps, source and
workflow policy, Dockerfile lint, and build-only runtime and devcontainer image
checks. Each pinned Debian Trixie image
asserts its interpreter version before running `make PYTHON=python3 check test-all`.
Test subprocesses resolve the same image interpreter. Fixtures receive private
HOME/XDG/TMPDIR paths; no host library or Docker socket is mounted.

`bash scripts/ci/check-python.sh 3.11` (or `3.15`) is the lane entrypoint. It
requires the real domain backend before invoking tests, so a missing core tool
cannot silently turn the functional suite into a skip. Existing optional format
or codec skips remain visible in unittest output. Native job logs retain the
combined check/test output and the producer exit code; the helper removes its
private temporary report and environment on success or failure.

Both compatibility lanes install and require real `ffmpeg` and `ffprobe`; missing encoders remain explicit test or operation failures.

The Python and policy steps install ShellCheck 0.12.0 from the checksum-verified
upstream release with `bash scripts/ci/install-shellcheck.sh`, because Debian
Trixie packages an older release. Local checks, hooks and CI then report the
same diagnostics.

`bash scripts/ci/check-policy.sh` runs the same pinned shared maintained-source
policy as the retired hosted Source lint workflow, followed by actionlint 1.7.12 and
zizmor 1.33.1 with offline medium-severity/medium-confidence thresholds. It
fetches immutable tooling revision `cbe2f2d4e393819c9041853aee2b055807fec90d`, uses
Ruff 0.17.7 and its locked Node dependencies, and removes invocation-owned
tooling, caches and the Python environment. Checks are credential-free.

## Repository CI groups

Use the [shared CI vocabulary](https://github.com/bolens/.github/blob/main/docs/woodpecker-transition.md#ci-organization):
`validate`, `test`, `site` and `publish` identify purpose, with descriptive
subgroups. These labels preserve existing workflow and protected-status names.

The current workflow identity remains `woodpecker`; required statuses keep that
identity until a separately reviewed migration. Use these canonical entrypoints
for local reproduction and Woodpecker execution:

| Phase / group | Woodpecker step | Local entrypoint |
| --- | --- | --- |
| `validate` / development | `development-environment` | `devenv test` |
| `validate` / source and workflow policy | `source-and-workflow-policy` | `bash scripts/ci/check-policy.sh` |
| `test` / Python 3.11 | `test-python-3-11` | `bash scripts/ci/check-python.sh 3.11` |
| `test` / Python 3.15 | `test-python-3-15` | `bash scripts/ci/check-python.sh 3.15` |
| `validate` / containers | `container-lint` | `hadolint --failure-threshold warning Dockerfile` (and `.devcontainer/Dockerfile`) |
| `validate` / runtime image | `runtime-image` (Docker inputs changed, or manual) | `make docker-build` |
| `validate` / devcontainer image | `devcontainer-image` (`.devcontainer/**` changed, or manual) | `docker build .devcontainer` |
| `validate` / Windows checkout | `windows.yml` `checkout-portability` (win01) | `git status --porcelain=v1 --untracked-files=no`; `git ls-files --eol` |
| `validate` / macOS checkout | `macos.yml` `checkout-portability` (mac01, cron `os-checks` or manual) | same as Windows |
| `site` / generated site | `make check` in the Python steps; hosted Pages deploys `site/` on main | `make check` verifies the committed generated site |
| `publish` / runtime container | hosted Docker/GHCR on main or dispatch | `make test-docker`; publication stays on trusted main |

The image steps use the unprivileged kaniko plugin with `dry-run`; they build
without registry credentials and push nothing. Woodpecker has no Docker daemon,
so it cannot run the built images: `make test-docker` runs in the hosted Docker
publish job against the exact image it pushes.

`windows.yml` runs on win01 (local backend, Git and PowerShell only) for main
pushes, pull requests and manual runs. It proves that an NTFS checkout leaves
tracked files unmodified and LF-terminated under `* text=auto eol=lf`; the
product itself still targets GNU/Linux. `macos.yml` runs the same checks in POSIX
sh on mac01, which is still being provisioned, so it runs only on the
`os-checks` cron or a manual run with `UTILS_OS_CHECKS=1` (or `macos`).

The Python helper delegates to the existing `make check test-all` command rather
than copying tests. Local compatibility reproduction requires the selected
interpreter first on PATH and the same real backend packages as the lane image.
The policy helper uses public downloads into a private temporary directory; it
does not install tools into the developer's environment.

## Delivery boundary

Require actual native PR and genuine-main success for
`ci/woodpecker/pr/woodpecker` and every applicable retained hosted check. Hosted
CI, Source lint and PR Docker jobs are retired; their tests, workflow security,
source policy and Dockerfile lint run in the native gate. A future
protected-check migration needs its own accepted source, settings and event
proof; an old green status on an unchanged commit does not establish a fresh run.

GitHub retains only what needs GitHub itself or a host Woodpecker lacks:

- [Docker](../.github/workflows/docker.yml) publishes the tested runtime image to
  GHCR with the repository token on main pushes and on dispatch.
- [Pages](../.github/workflows/pages.yml) deploys the committed `site/` on main
  pushes that change it, or on dispatch.
- [Development environment](../.github/workflows/devenv.yml) is a manual
  `workflow_dispatch` fallback for the macOS `devenv test` and for running the
  actual Linux development and devcontainer images. Woodpecker cannot run built
  images and mac01 has no Nix yet; dispatch it for devenv, devcontainer or
  Nix-lock changes until mac01 gets Nix.
- Spec Kit, auto-assignment and Dependabot remain forge-only automation.
- [Pull request labels](../.github/workflows/pr-labeler.yml) label
  same-repository pull requests by changed area from `.github/labeler.yml`.

This change creates no release tag or product version. Recover through a
corrective or revert PR without changing media.
