#!/usr/bin/env bash
# Install the pinned upstream ShellCheck release so CI, hooks and local checks agree.
# Debian trixie packages an older ShellCheck that lacks current diagnostics.
set -euo pipefail
version=v0.12.0
sha256=28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754
destination=${1:-/usr/local/bin}
scratch=$(mktemp -d "${TMPDIR:-/tmp}/utility-shellcheck.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
curl --fail --silent --show-error --location --retry 3 \
  --output "$scratch/shellcheck.tar.xz" \
  "https://github.com/koalaman/shellcheck/releases/download/$version/shellcheck-$version.linux.x86_64.tar.xz"
printf '%s  %s\n' "$sha256" "$scratch/shellcheck.tar.xz" | sha256sum --check --strict
tar -xJf "$scratch/shellcheck.tar.xz" -C "$scratch" "shellcheck-$version/shellcheck"
install -m 0755 "$scratch/shellcheck-$version/shellcheck" "$destination/shellcheck"
"$destination/shellcheck" --version
