# Changelog

## Unreleased

- Move pull-request validation to Woodpecker: Dockerfile lint, build-only runtime and devcontainer image checks, and Windows and macOS checkout checks join the existing gate. Hosted CI, Source lint and PR Docker jobs are removed; GitHub keeps GHCR publication, Pages deployment and a manual development-environment fallback. The README badge now shows Woodpecker status.
- Update pinned tooling: the newest CI lane moves from Python 3.14 to 3.15 (3.11 stays the minimum), CI and the devcontainer install ShellCheck 0.12.0 from the verified upstream release, Ruff 0.17.7, zizmor 1.33.1, Nix 2.36.0, Node 26 for the policy step, refreshed image digests, and current shared tooling and devenv locks.

- Reject symlinks hidden by parent-path normalization before reading inputs or publishing outputs.
- Reject symlinked configuration and manifest paths. Use regular files for these inputs; dangling default-config links now report an error.

- Add repeatable `--exclude` globs for batch source selection, tree comparisons, and manifest verification. Folder packing rejects exclusions.

- Add `library-summary` to the CLI and read-only MCP server for file counts, total bytes, empty files, size ranges, and extension totals without reading media contents.

- Verify saved `hash-manifest` responses directly, while retaining support for bare entry arrays. Reject malformed manifests and ambiguous relative paths.
- Skip hashing files with unique byte sizes during duplicate detection.
- Bound queued batch operations to twice the worker count while preserving report order.

## 0.1.0

Initial command suites with source retention, verified output publication, batch processing, JSON reports, read-only MCP, fixture tests, and a searchable GitHub Pages command index with an Archify architecture diagram.
