# Changelog

Every change to AtticAPI, the API contract the Attic server and apps share, newest first.
Each released version's section becomes the notes on its `v` tag and GitHub release.

Entries go under **Unreleased** as they land, grouped as Added, Changed, Fixed or Removed.
Releasing renames Unreleased to the version and date (the `release` skill does it).

## [Unreleased]

### Added

- `Endpoint.thumbnail`, `deletedItems` and `rewind`, with `ThumbnailSize`, `RewindRequest`,
  `RewindPlan` and `RewindEntry`. Needs a server with these features.
- `ItemDTO.snippet`: the passage that matched in a search inside files.
- `ServerInfo.features` and `ServerFeature`, so apps can hide what an older server can't do.

## [0.1.0] - 2026-12-13

The first release of the shared models: items with stable IDs and two version counters,
users, roles, quotas, devices and sign-in, the change feed and chunked uploads, share links
and shared folder members, server info, invite links and admin reports, and every API path
in one place.

### Added

- `ServerInfo.passkeys` and `BrowserSignIn.passkeyURL`, for signing in with a passkey in
  the apps' browser sheet. Needs a server and apps with passkey support.
- Google and Apple sign-in providers and identities, with their endpoints.
- An admin request to set a person's password.
- People to share folders with, and who can invite.
- Server info carries a separate HTTPS home address for the apps.
- Invite links open as web pages, and the apps read either form.
- Each person's choice of how long their public links last.
- Users carry how much space they have left (`availableBytes`).

[Unreleased]: https://github.com/anthonycastelli/attic-api/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/anthonycastelli/attic-api/releases/tag/v0.1.0
