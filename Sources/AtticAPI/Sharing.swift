import Foundation

public enum ShareLinkKind: String, Codable, Sendable, CaseIterable {
    /// Anyone with the link can view and download.
    case `public`
    /// Needs a password, and optionally an Attic sign-in.
    case `private`

    /// Public links expire in 30 days and private links in 7 unless set otherwise.
    public var defaultExpiryDays: Int {
        switch self {
        case .public: 30
        case .private: 7
        }
    }
}

public struct CreateShareLinkRequest: Codable, Sendable {
    public var kind: ShareLinkKind
    public var password: String?
    /// `nil` uses the default: the person's own choice for public links, 7 days for
    /// private ones. 0 means never (if the admin allows it).
    public var expiresInDays: Int?
    public var requireSignIn: Bool
    public var allowDownload: Bool
    /// Stop allowing downloads after this many. `nil` for no limit.
    public var maxDownloads: Int?
    /// A file request: people with the link can add files to the folder but see none of
    /// what's in it. Only for folders.
    public var isFileRequest: Bool?

    public init(
        kind: ShareLinkKind,
        password: String? = nil,
        expiresInDays: Int? = nil,
        requireSignIn: Bool = false,
        allowDownload: Bool = true,
        maxDownloads: Int? = nil,
        isFileRequest: Bool? = nil,
    ) {
        self.kind = kind
        self.password = password
        self.expiresInDays = expiresInDays
        self.requireSignIn = requireSignIn
        self.allowDownload = allowDownload
        self.maxDownloads = maxDownloads
        self.isFileRequest = isFileRequest
    }
}

/// How long a person's new public links last, from `GET /api/v1/me/link-preferences`.
/// Each person sets it for themselves; links already made keep their dates.
public struct LinkPreferencesDTO: Codable, Sendable, Hashable {
    /// Days a new public link lasts; 0 means it never expires.
    public var publicLinkExpiryDays: Int
    /// The longest the admin allows; 0 means no limit. Longer choices are capped to it.
    public var maxLinkExpiryDays: Int

    /// What the apps offer: 30, 60 or 90 days, or never (0).
    public static let choices = [30, 60, 90, 0]

    public init(publicLinkExpiryDays: Int, maxLinkExpiryDays: Int) {
        self.publicLinkExpiryDays = publicLinkExpiryDays
        self.maxLinkExpiryDays = maxLinkExpiryDays
    }

    /// Whether the admin's limit allows a choice.
    public func allows(_ days: Int) -> Bool {
        self.maxLinkExpiryDays == 0 || (days > 0 && days <= self.maxLinkExpiryDays)
    }
}

/// `PUT /api/v1/me/link-preferences`. `publicLinkExpiryDays` is one of `LinkPreferencesDTO.choices`.
public struct UpdateLinkPreferencesRequest: Codable, Sendable {
    public var publicLinkExpiryDays: Int

    public init(publicLinkExpiryDays: Int) {
        self.publicLinkExpiryDays = publicLinkExpiryDays
    }
}

public struct ShareLinkDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var token: String
    public var url: URL
    public var itemID: UUID
    public var itemName: String
    public var kind: ShareLinkKind
    public var createdBy: String
    public var createdAt: Date
    public var expiresAt: Date?
    public var hasPassword: Bool
    public var requireSignIn: Bool
    public var allowDownload: Bool
    public var downloadCount: Int
    public var revokedAt: Date?
    /// The link uses the home address because remote access isn't set up yet, so it
    /// only works on the home network.
    public var isHomeOnly: Bool
    /// Downloads stop after this many. Missing from older servers.
    public var maxDownloads: Int?
    /// How many times the link's page was opened, and when last. Missing from older servers.
    public var viewCount: Int?
    public var lastViewedAt: Date?
    /// Where it was last opened, as a two-letter country code, when the server can tell.
    public var lastViewedCountry: String?
    /// A file request, and how many files people added through it.
    public var isFileRequest: Bool?
    public var uploadCount: Int?

    public init(
        id: UUID,
        token: String,
        url: URL,
        itemID: UUID,
        itemName: String,
        kind: ShareLinkKind,
        createdBy: String,
        createdAt: Date,
        expiresAt: Date?,
        hasPassword: Bool,
        requireSignIn: Bool,
        allowDownload: Bool,
        downloadCount: Int,
        revokedAt: Date?,
        isHomeOnly: Bool,
        maxDownloads: Int? = nil,
        viewCount: Int? = nil,
        lastViewedAt: Date? = nil,
        lastViewedCountry: String? = nil,
        isFileRequest: Bool? = nil,
        uploadCount: Int? = nil,
    ) {
        self.id = id
        self.token = token
        self.url = url
        self.itemID = itemID
        self.itemName = itemName
        self.kind = kind
        self.createdBy = createdBy
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.hasPassword = hasPassword
        self.requireSignIn = requireSignIn
        self.allowDownload = allowDownload
        self.downloadCount = downloadCount
        self.revokedAt = revokedAt
        self.isHomeOnly = isHomeOnly
        self.maxDownloads = maxDownloads
        self.viewCount = viewCount
        self.lastViewedAt = lastViewedAt
        self.lastViewedCountry = lastViewedCountry
        self.isFileRequest = isFileRequest
        self.uploadCount = uploadCount
    }

    public enum State: String, Sendable {
        case active
        case expired
        case revoked
    }

    public func state(at now: Date = Date()) -> State {
        if self.revokedAt != nil { return .revoked }
        if let expiresAt, expiresAt <= now { return .expired }
        return .active
    }
}

public enum SpaceRole: String, Codable, Sendable, CaseIterable {
    case viewer
    case editor
}

public struct SpaceMemberDTO: Codable, Sendable, Hashable {
    public var userID: UUID
    public var username: String
    public var displayName: String
    public var role: SpaceRole
    public var isOwner: Bool

    public init(userID: UUID, username: String, displayName: String, role: SpaceRole, isOwner: Bool) {
        self.userID = userID
        self.username = username
        self.displayName = displayName
        self.role = role
        self.isOwner = isOwner
    }
}

/// `POST /items/{id}/share`: turns a folder in the caller's space into a shared folder
/// (if it isn't one yet) and invites a member.
public struct ShareFolderRequest: Codable, Sendable {
    public var username: String
    public var role: SpaceRole

    public init(username: String, role: SpaceRole) {
        self.username = username
        self.role = role
    }
}

public struct SharingInfoDTO: Codable, Sendable {
    public var spaceID: UUID?
    public var members: [SpaceMemberDTO]
    public var links: [ShareLinkDTO]
    /// Whether the caller can invite people to this folder: their own folder (not their top
    /// folder), or a shared folder they own. `nil` from servers before 0.2.
    public var canInvite: Bool?

    public init(spaceID: UUID?, members: [SpaceMemberDTO], links: [ShareLinkDTO], canInvite: Bool? = nil) {
        self.spaceID = spaceID
        self.members = members
        self.links = links
        self.canInvite = canInvite
    }
}
