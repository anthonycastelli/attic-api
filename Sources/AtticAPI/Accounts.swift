import Foundation

public enum UserRole: String, Codable, Sendable, CaseIterable, Comparable {
    case guest
    case member
    case admin
    case owner

    private var rank: Int {
        switch self {
        case .guest: 0
        case .member: 1
        case .admin: 2
        case .owner: 3
        }
    }

    public static func < (lhs: UserRole, rhs: UserRole) -> Bool { lhs.rank < rhs.rank }

    public var isAdmin: Bool { self >= .admin }
}

public enum UserStatus: String, Codable, Sendable, CaseIterable {
    /// Created by an admin, invite not redeemed yet.
    case invited
    case active
    /// Sign-in and sync blocked; files kept.
    case disabled
}

/// Someone on the server, as the Share with… pickers list them.
public struct PersonDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var username: String
    public var displayName: String

    public init(id: UUID, username: String, displayName: String) {
        self.id = id
        self.username = username
        self.displayName = displayName
    }
}

public struct UserDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var username: String
    public var displayName: String
    public var email: String?
    public var role: UserRole
    /// `nil` means unlimited.
    public var quotaBytes: Int64?
    public var usedBytes: Int64
    public var canSharePublic: Bool
    public var status: UserStatus
    /// The user's own root folder.
    public var rootItemID: UUID?
    public var lastSeenAt: Date?
    /// Space this person can still use: what's left of their quota or of the server's disk,
    /// whichever is smaller. `nil` from older servers.
    public var availableBytes: Int64?

    public init(
        id: UUID,
        username: String,
        displayName: String,
        email: String?,
        role: UserRole,
        quotaBytes: Int64?,
        usedBytes: Int64,
        canSharePublic: Bool,
        status: UserStatus,
        rootItemID: UUID?,
        lastSeenAt: Date?,
        availableBytes: Int64? = nil,
    ) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.email = email
        self.role = role
        self.quotaBytes = quotaBytes
        self.usedBytes = usedBytes
        self.canSharePublic = canSharePublic
        self.status = status
        self.rootItemID = rootItemID
        self.lastSeenAt = lastSeenAt
        self.availableBytes = availableBytes
    }

    /// 0...1, or `nil` when the quota is unlimited.
    public var quotaFraction: Double? {
        guard let quotaBytes, quotaBytes > 0 else { return nil }
        return min(1, Double(self.usedBytes) / Double(quotaBytes))
    }

    public var quotaLevel: QuotaLevel { QuotaLevel(fraction: self.quotaFraction) }

    /// The most this person can hold: used plus what's still available, so someone without a
    /// quota sees the server's disk. Falls back to the quota alone from older servers.
    public var storageTotalBytes: Int64? {
        if let availableBytes { return self.usedBytes + max(0, availableBytes) }
        return self.quotaBytes
    }

    /// How full the storage meter is, against `storageTotalBytes`.
    public var storageFraction: Double? {
        guard let total = self.storageTotalBytes, total > 0 else { return nil }
        return min(1, Double(self.usedBytes) / Double(total))
    }

    /// The meter's color: normal, then warning at 80%, critical at 95%.
    public var storageLevel: QuotaLevel { QuotaLevel(fraction: self.storageFraction) }
}

/// Warnings at 80% and 95%, a hard stop at 100%.
public enum QuotaLevel: String, Codable, Sendable {
    case normal
    case warning
    case critical
    case full

    public init(fraction: Double?) {
        guard let fraction else {
            self = .normal
            return
        }
        switch fraction {
        case 1...: self = .full
        case 0.95...: self = .critical
        case 0.8...: self = .warning
        default: self = .normal
        }
    }
}

public enum DevicePlatform: String, Codable, Sendable, CaseIterable {
    case macOS
    case iOS
    case web
    case mcp
    case other
}

public struct DeviceDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var name: String
    public var platform: DevicePlatform
    public var createdAt: Date
    public var lastSeenAt: Date?
    public var isCurrent: Bool

    public init(
        id: UUID,
        name: String,
        platform: DevicePlatform,
        createdAt: Date,
        lastSeenAt: Date?,
        isCurrent: Bool,
    ) {
        self.id = id
        self.name = name
        self.platform = platform
        self.createdAt = createdAt
        self.lastSeenAt = lastSeenAt
        self.isCurrent = isCurrent
    }
}

// MARK: - Auth requests

public struct LoginRequest: Codable, Sendable {
    public var username: String
    public var password: String
    public var deviceName: String
    public var platform: DevicePlatform
    /// Six-digit TOTP code, when two-factor is on.
    public var totpCode: String?

    public init(
        username: String,
        password: String,
        deviceName: String,
        platform: DevicePlatform,
        totpCode: String? = nil,
    ) {
        self.username = username
        self.password = password
        self.deviceName = deviceName
        self.platform = platform
        self.totpCode = totpCode
    }
}

public struct RedeemInviteRequest: Codable, Sendable {
    public var code: String
    public var password: String
    public var deviceName: String
    public var platform: DevicePlatform

    public init(code: String, password: String, deviceName: String, platform: DevicePlatform) {
        self.code = code
        self.password = password
        self.deviceName = deviceName
        self.platform = platform
    }
}

public struct RefreshRequest: Codable, Sendable {
    public var refreshToken: String

    public init(refreshToken: String) {
        self.refreshToken = refreshToken
    }
}

public struct ChangePasswordRequest: Codable, Sendable {
    public var currentPassword: String
    public var newPassword: String

    public init(currentPassword: String, newPassword: String) {
        self.currentPassword = currentPassword
        self.newPassword = newPassword
    }
}

/// Sign-in and refresh both answer with a fresh pair of tokens.
public struct TokenResponse: Codable, Sendable {
    public var accessToken: String
    /// Seconds until `accessToken` expires (15 minutes).
    public var expiresIn: Int
    public var refreshToken: String
    public var deviceID: UUID
    public var user: UserDTO

    public init(accessToken: String, expiresIn: Int, refreshToken: String, deviceID: UUID, user: UserDTO) {
        self.accessToken = accessToken
        self.expiresIn = expiresIn
        self.refreshToken = refreshToken
        self.deviceID = deviceID
        self.user = user
    }
}
