import Foundation

/// `GET /api/v1/server-info`, unauthenticated. The apps learn both addresses here at
/// sign-in and pick up changes the next time they connect.
public struct ServerInfo: Codable, Sendable, Hashable {
    /// Stable for the life of the server; the LAN probe only accepts a server whose ID
    /// matches the one saved at sign-in.
    public var serverID: UUID
    public var name: String
    public var version: String
    public var apiVersion: Int
    /// The home address for browsers and links, such as `http://intersect.local:8080`.
    public var lanURL: URL?
    /// The home address for the apps over HTTPS, such as `https://intersect.local:8443`,
    /// when it differs from `lanURL`. Its certificate is Attic's own, which the apps pin and
    /// browsers don't trust. Missing from servers older than the field.
    public var lanSecureURL: URL?
    public var remoteURL: URL?
    public var publicLinksEnabled: Bool
    public var mcpEnabled: Bool
    /// SHA-256 of the LAN certificate's public key, base64, for pinning.
    public var lanCertificatePin: String?
    /// Sign-in methods besides a password that this server accepts from the apps.
    /// Missing from servers older than the field.
    public var signInProviders: [SignInProvider]?
    /// Whether this server signs in with passkeys, through the browser sheet at its public
    /// address. Missing from servers older than the feature.
    public var passkeys: Bool?
    /// What this server can do beyond the basics, as `ServerFeature` raw values. Missing
    /// from servers older than the field, which have none of them.
    public var features: [String]?
    /// The newest release of the Attic server, as this server last read it from GitHub,
    /// whether or not it's newer than `version` (see `hasUpdate`). Missing from servers
    /// older than the field, and when the server hasn't been able to check.
    public var latestRelease: ServerRelease?

    public init(
        serverID: UUID,
        name: String,
        version: String,
        apiVersion: Int,
        lanURL: URL?,
        remoteURL: URL?,
        publicLinksEnabled: Bool,
        mcpEnabled: Bool,
        lanCertificatePin: String?,
        signInProviders: [SignInProvider]? = nil,
        lanSecureURL: URL? = nil,
        passkeys: Bool? = nil,
        features: [String]? = nil,
        latestRelease: ServerRelease? = nil,
    ) {
        self.serverID = serverID
        self.name = name
        self.version = version
        self.apiVersion = apiVersion
        self.lanURL = lanURL
        self.remoteURL = remoteURL
        self.publicLinksEnabled = publicLinksEnabled
        self.mcpEnabled = mcpEnabled
        self.lanCertificatePin = lanCertificatePin
        self.signInProviders = signInProviders
        self.lanSecureURL = lanSecureURL
        self.passkeys = passkeys
        self.features = features
        self.latestRelease = latestRelease
    }

    /// Whether the server offers a feature. Older servers offer none.
    public func supports(_ feature: ServerFeature) -> Bool {
        self.features?.contains(feature.rawValue) ?? false
    }
}

/// A feature a server may or may not have, by name, so apps can hide what it can't do.
/// Unknown names from newer servers are ignored.
public struct ServerFeature: RawRepresentable, Hashable, Sendable, Codable {
    public var rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// `GET items/:id/thumbnail` draws pictures of photos, videos, PDFs and song covers.
    public static let thumbnails = ServerFeature(rawValue: "thumbnails")
    /// Search also matches words inside files, and results carry a snippet.
    public static let contentSearch = ServerFeature(rawValue: "content-search")
    /// `GET items/:id/deleted` lists what was deleted from a folder.
    public static let deletedItems = ServerFeature(rawValue: "deleted-items")
    /// `POST items/:id/rewind` puts a folder back as it was at an earlier time.
    public static let rewind = ServerFeature(rawValue: "rewind")
    /// `PUT/DELETE items/:id/star`, `GET starred` and `GET recent`; items carry `isStarred`.
    public static let stars = ServerFeature(rawValue: "stars")
    /// `GET/POST items/:id/comments` and `DELETE comments/:id`.
    public static let comments = ServerFeature(rawValue: "comments")
    /// `GET notifications`: what others did in your shared folders, comments, mentions and
    /// files added through your file requests.
    public static let notifications = ServerFeature(rawValue: "notifications")
    /// Links can be file requests, can stop after a number of downloads, and report views.
    public static let fileRequests = ServerFeature(rawValue: "file-requests")
    /// `GET index` lists every item the caller can see, page by page, for Spotlight.
    public static let itemIndex = ServerFeature(rawValue: "item-index")
    /// `GET me/storage` reports what takes up the caller's space: kinds of files, the
    /// largest ones, duplicates, old videos, versions and the trash.
    public static let storageReport = ServerFeature(rawValue: "storage-report")
    /// Folder links open as a gallery when they're mostly photos and videos, and offer
    /// everything as one zip.
    public static let galleryLinks = ServerFeature(rawValue: "gallery-links")
    /// The server checks GitHub for its own new releases (`ServerInfo.latestRelease`), and
    /// admins install them from `ServerRelease.updatePagePath` in its web app.
    public static let updates = ServerFeature(rawValue: "updates")
}

/// What a sign-in QR code carries: `attic://join?server=…&code=…`.
public struct InviteLink: Sendable, Hashable {
    public var server: URL
    public var code: String

    public init(server: URL, code: String) {
        self.server = server
        self.code = code
    }

    public var url: URL {
        var components = URLComponents()
        components.scheme = "attic"
        components.host = "join"
        components.queryItems = [
            URLQueryItem(name: "server", value: self.server.absoluteString),
            URLQueryItem(name: "code", value: self.code),
        ]
        return components.url!
    }

    /// The invite as a web page on the server, `https://server/join/<code>`. It opens in any
    /// browser, where the person picks a password, and offers the app from there.
    public var webURL: URL {
        self.server.appendingPathComponent("join").appendingPathComponent(self.code)
    }

    public init?(url: URL) {
        if url.scheme == "http" || url.scheme == "https" {
            let parts = url.pathComponents.filter { $0 != "/" }
            guard parts.count >= 2, parts[parts.count - 2] == "join",
                  var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
            else { return nil }
            components.path = "/" + parts.dropLast(2).joined(separator: "/")
            if components.path == "/" { components.path = "" }
            components.query = nil
            components.fragment = nil
            guard let server = components.url else { return nil }
            self.server = server
            self.code = parts[parts.count - 1]
            return
        }
        guard url.scheme == "attic", url.host == "join",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
              let server = items.first(where: { $0.name == "server" })?.value.flatMap(URL.init(string:)),
              let code = items.first(where: { $0.name == "code" })?.value
        else { return nil }
        self.server = server
        self.code = code
    }
}

// MARK: - Admin

public struct AdminCreateUserRequest: Codable, Sendable {
    public var username: String
    public var displayName: String
    public var email: String?
    public var role: UserRole
    public var quotaBytes: Int64?
    public var canSharePublic: Bool

    public init(
        username: String,
        displayName: String,
        email: String? = nil,
        role: UserRole = .member,
        quotaBytes: Int64? = nil,
        canSharePublic: Bool = true,
    ) {
        self.username = username
        self.displayName = displayName
        self.email = email
        self.role = role
        self.quotaBytes = quotaBytes
        self.canSharePublic = canSharePublic
    }
}

/// A user just created, with the one-time code they redeem in the app.
public struct AdminCreatedUser: Codable, Sendable {
    public var user: UserDTO
    public var inviteCode: String
    public var inviteURL: URL

    public init(user: UserDTO, inviteCode: String, inviteURL: URL) {
        self.user = user
        self.inviteCode = inviteCode
        self.inviteURL = inviteURL
    }
}

public struct AdminUpdateUserRequest: Codable, Sendable {
    public var displayName: String?
    public var email: String?
    public var role: UserRole?
    /// Set `clearQuota` to make the quota unlimited.
    public var quotaBytes: Int64?
    public var clearQuota: Bool?
    public var canSharePublic: Bool?
    public var status: UserStatus?

    public init(
        displayName: String? = nil,
        email: String? = nil,
        role: UserRole? = nil,
        quotaBytes: Int64? = nil,
        clearQuota: Bool? = nil,
        canSharePublic: Bool? = nil,
        status: UserStatus? = nil,
    ) {
        self.displayName = displayName
        self.email = email
        self.role = role
        self.quotaBytes = quotaBytes
        self.clearQuota = clearQuota
        self.canSharePublic = canSharePublic
        self.status = status
    }
}

public struct StorageReport: Codable, Sendable {
    public var volumeTotalBytes: Int64
    public var volumeFreeBytes: Int64
    public var atticUsedBytes: Int64
    public var reserveFraction: Double
    public var users: [UserUsage]

    public struct UserUsage: Codable, Sendable, Hashable {
        public var userID: UUID
        public var username: String
        public var usedBytes: Int64
        public var quotaBytes: Int64?

        public init(userID: UUID, username: String, usedBytes: Int64, quotaBytes: Int64?) {
            self.userID = userID
            self.username = username
            self.usedBytes = usedBytes
            self.quotaBytes = quotaBytes
        }
    }

    public init(
        volumeTotalBytes: Int64,
        volumeFreeBytes: Int64,
        atticUsedBytes: Int64,
        reserveFraction: Double,
        users: [UserUsage],
    ) {
        self.volumeTotalBytes = volumeTotalBytes
        self.volumeFreeBytes = volumeFreeBytes
        self.atticUsedBytes = atticUsedBytes
        self.reserveFraction = reserveFraction
        self.users = users
    }
}

public struct HealthReport: Codable, Sendable {
    public var version: String
    public var startedAt: Date
    public var uptimeSeconds: Int
    public var lastBackupAt: Date?
    public var lastReconcileAt: Date?
    public var itemCount: Int
    public var helpers: [HelperStatus]
    public var recentErrors: [String]

    public struct HelperStatus: Codable, Sendable, Hashable {
        public var name: String
        public var state: String

        public init(name: String, state: String) {
            self.name = name
            self.state = state
        }
    }

    public init(
        version: String,
        startedAt: Date,
        uptimeSeconds: Int,
        lastBackupAt: Date?,
        lastReconcileAt: Date?,
        itemCount: Int,
        helpers: [HelperStatus],
        recentErrors: [String],
    ) {
        self.version = version
        self.startedAt = startedAt
        self.uptimeSeconds = uptimeSeconds
        self.lastBackupAt = lastBackupAt
        self.lastReconcileAt = lastReconcileAt
        self.itemCount = itemCount
        self.helpers = helpers
        self.recentErrors = recentErrors
    }
}

/// An admin sets someone's password, for when they've forgotten it (there's no email reset).
public struct AdminSetPasswordRequest: Codable, Sendable {
    public var password: String
    /// Signs out every device they're signed in on, so only the new password works.
    public var signOutDevices: Bool

    public init(password: String, signOutDevices: Bool = true) {
        self.password = password
        self.signOutDevices = signOutDevices
    }
}
