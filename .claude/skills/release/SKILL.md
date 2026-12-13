---
name: release
description: Release a new version of AtticAPI, the shared API models. Brings CHANGELOG.md up to date, renames Unreleased to the new version, commits and pushes "Release X.Y.Z", starts the Test and Release workflow on GitHub, and follows it until the tests pass and GitHub has made the annotated vX.Y.Z tag and release with the changelog's notes. Use when asked to release, ship, cut or tag a version of AtticAPI or bump its version.
---

# Release AtticAPI

GitHub tags the release, not you. `.github/workflows/release.yml` runs the tests on Linux,
and only once they pass does it create the annotated `vX.Y.Z` tag (its message is the
version's CHANGELOG.md section) and the GitHub release. Never push a `v` tag by hand: a
failed run must leave no tag, so the same version can run again.

The server and the apps build AtticAPI from a folder beside them (and the server's CI from
`main`), not from a tag, so a release records a point in the contract; it doesn't ship
anything by itself. When Unreleased has changes the server or apps depend on, mention that
they need their own releases too.

Stage only the files named here, never `git add -A`.

## 1. Check the starting point

```bash
git fetch origin --tags
git status -sb
git describe --tags --abbrev=0 2>/dev/null || echo "no release yet"
```

Be on `main`, level with `origin/main` (pull with `--rebase` if behind). Everything in this
release must already be committed and pushed: the workflow tests what is on GitHub.

## 2. Bring the changelog up to date

```bash
last=$(git describe --tags --abbrev=0 2>/dev/null)
git log --reverse --format='%h %s%n%b' ${last:+$last..}origin/main
```

Compare those commits with `## [Unreleased]` in CHANGELOG.md and add a line for any model or
API change that's missing, under Added, Changed, Fixed or Removed. Flag anything that breaks
older servers or apps (a renamed field, a removed path). Drop empty headings. If nothing
changed since the last tag, say so and stop.

## 3. Pick the version

Use the version the user gave. With no release yet, the first is 0.1.0. Otherwise bump the
patch of the last tag; suggest a minor bump for a breaking change to the contract, and ask
before a major one. The version must be new
(`git rev-parse -q --verify refs/tags/vX.Y.Z` prints nothing).

## 4. Write the release into the changelog

In CHANGELOG.md:

- Rename `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD` (today) and put a new empty
  `## [Unreleased]` above it.
- At the bottom, point `[Unreleased]` at
  `https://github.com/anthonycastelli/attic-api/compare/vX.Y.Z...HEAD` and add
  `[X.Y.Z]: https://github.com/anthonycastelli/attic-api/compare/vPREV...vX.Y.Z`, or for
  the first release `.../attic-api/releases/tag/vX.Y.Z`.

Show the user the new section before going on.

## 5. Commit and push

```bash
git add CHANGELOG.md
git commit -m "Release X.Y.Z"
git push origin main
```

## 6. Start the run

```bash
gh workflow run release.yml -R anthonycastelli/attic-api -f version=X.Y.Z
sleep 5
gh run list -R anthonycastelli/attic-api -w release.yml -L 1 --json databaseId,headSha,status,url
```

Check the run's `headSha` is the release commit (`git rev-parse HEAD`), give the user its
URL, and follow it in the background:

```bash
gh run watch <run-id> -R anthonycastelli/attic-api --exit-status --interval 30
```

## 7. Finish

When the run succeeds:

```bash
git fetch origin --tags --force
git tag -n99 vX.Y.Z | head -20
gh release view vX.Y.Z -R anthonycastelli/attic-api --json url,name
```

Report the release URL. If the run fails, nothing is tagged: read
`gh run view <run-id> --log-failed`, explain it, fix it in a normal commit, push, and run the
workflow again with the same version.
