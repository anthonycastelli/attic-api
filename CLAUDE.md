# AtticAPI

## Changelog

- Every change to the models or API paths also adds a line to `CHANGELOG.md` under
  `## [Unreleased]` (Added, Changed, Fixed or Removed). Say when a change needs a server or
  app update to match. Docs-, test- and CI-only changes may skip it.
- To release, use the `release` skill (`.claude/skills/release`). It renames Unreleased to
  the version, commits `Release X.Y.Z`, pushes and runs `release.yml`. Tests run on Linux
  on every push to `main`; a release doesn't rerun them but checks its commit's push run
  passed, and only then makes the annotated `vX.Y.Z` tag and GitHub release from the changelog.
  Never push a `v` tag by hand.
