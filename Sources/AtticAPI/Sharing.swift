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
    /// `nil` uses the kind's default; 0 means never (if the admin allows it).
    public var expiresInDays: Int?
    public var requireSignIn: Bool
    public var allowDownload: Bool

    public init(
        kind: ShareLinkKind,
        password: String? = nil,
        expiresInDays: Int? = nil,
        requireSignIn: Bool = false,
        allowDownload: Bool = true,
    ) {
        self.kind = kind
        self.password = password
        self.expiresInDays = expiresInDays
        self.requireSignIn = requireSignIn
        self.allowDownload = allowDownload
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
