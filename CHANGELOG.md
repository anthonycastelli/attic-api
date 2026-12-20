# Changelog

Every change to AtticAPI, the API contract the Attic server and apps share, newest first.
Each released version's section becomes the notes on its `v` tag and GitHub release.

Entries go under **Unreleased** as they land, grouped as Added, Changed, Fixed or Removed.
Releasing renames Unreleased to the version and date (the `release` skill does it).

## [Unreleased]

## [0.1.1] - 2026-12-20

### Added

- Update notices: `ServerInfo.latestRelease` (a `ServerRelease`) and `ServerInfo.hasUpdate`,
  `ServerFeature.updates`, `ServerRelease.updatePagePath` for the web app's update page, and
  `ReleaseVersion` to compare versions. Optional, so older servers and apps still decode;
  needs a server with the `updates` feature.
- `NotificationDTO.itemPath`: where the item is, as the person sees it ("My Attic/Projects/Traps_01"). Optional; older servers leave it out.
- `Endpoint.itemIndex`: every item the caller can see, a page at a time, for Spotlight.
  Needs a server with the `item-index` feature.
- `Endpoint.myStorage` and `SpaceReport`, with `StorageCategory`, `StorageFile` and
  `DuplicateGroup`: what takes up someone's space. Needs a server with the
  `storage-report` feature.
- `ServerFeature.galleryLinks`: folder links open as a gallery and download as one zip.
- Stars, Recent, comments and notifications: `Endpoint.star`, `starred`, `recent`,
  `comments`, `comment`, `notifications` and `readNotifications`, with `CommentDTO`,
  `CreateCommentRequest`, `NotificationDTO`, `NotificationsPage`, `ReadNotificationsRequest`
  and `ItemDTO.isStarred`. Needs a server with the `stars`, `comments` and `notifications`
  features; apps must update to show them.
- File requests and link limits: `CreateShareLinkRequest.isFileRequest` and `maxDownloads`,
  and `ShareLinkDTO.isFileRequest`, `uploadCount`, `maxDownloads`, `viewCount`,
  `lastViewedAt` and `lastViewedCountry`. All optional, so older servers and apps still
  decode them; needs a server with the `file-requests` feature.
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

[Unreleased]: https://github.com/anthonycastelli/attic-api/compare/v0.1.1...HEAD
[0.1.1]: https://github.com/anthonycastelli/attic-api/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/anthonycastelli/attic-api/releases/tag/v0.1.0
