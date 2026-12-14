import Foundation

/// Every path the apps call, relative to the server's base URL. Keeping them here means
/// the server's routes and the clients' requests can't drift apart.
public enum Endpoint {
    public static let apiVersion = 1
    public static let prefix = "api/v1"

    public static let serverInfo = "api/v1/server-info"

    // Auth
    public static let login = "api/v1/auth/login"
    public static let refresh = "api/v1/auth/refresh"
    public static let logout = "api/v1/auth/logout"
    public static let redeemInvite = "api/v1/auth/redeem-invite"
    public static let signInWithApple = "api/v1/auth/apple"
    public static let exchangeCode = "api/v1/auth/exchange"

    // Me
    public static let me = "api/v1/me"
    /// Everyone a folder can be shared with: the server's other active accounts.
    public static let people = "api/v1/people"
    public static let myDevices = "api/v1/me/devices"
    public static func myDevice(_ id: UUID) -> String { "api/v1/me/devices/\(id.uuidString)" }
    public static let myPassword = "api/v1/me/password"
    /// `GET` and `PUT`: how long the person's new public links last.
    public static let myLinkPreferences = "api/v1/me/link-preferences"
    public static let myIdentities = "api/v1/me/identities"
    public static func myIdentity(_ id: UUID) -> String { "api/v1/me/identities/\(id.uuidString)" }
    public static let linkApple = "api/v1/me/identities/apple"
    public static let linkGoogleStart = "api/v1/me/identities/google/start"

    // Tree
    public static let items = "api/v1/items"
    public static func item(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)" }
    public static func children(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/children" }
    public static func content(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/content" }
    public static func versions(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/versions" }
    public static func restoreVersion(_ id: UUID, _ version: Int64) -> String {
        "api/v1/items/\(id.uuidString)/versions/\(version)/restore"
    }

    public static func versionContent(_ id: UUID, _ version: Int64) -> String {
        "api/v1/items/\(id.uuidString)/versions/\(version)/content"
    }

    /// `GET`, a JPEG of the file at most `size` pixels a side, or 404 when there's no
    /// picture to draw. Query: `size` (a `ThumbnailSize`), and `version` to cache by.
    public static func thumbnail(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/thumbnail" }
    /// `GET`, the folder's deleted items still in the trash, as `[TrashEntryDTO]`.
    public static func deletedItems(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/deleted" }
    /// `POST` a `RewindRequest`, answered with a `RewindPlan`.
    public static func rewind(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/rewind" }

    public static let search = "api/v1/search"
    /// Every item the caller can see, by ID, a page at a time.
    public static let itemIndex = "api/v1/index"
    /// What takes up the caller's space.
    public static let myStorage = "api/v1/me/storage"

    // Stars, recents, comments and notifications
    public static func star(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/star" }
    public static let starred = "api/v1/starred"
    public static let recent = "api/v1/recent"
    public static func comments(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/comments" }
    public static func comment(_ id: UUID) -> String { "api/v1/comments/\(id.uuidString)" }
    public static let notifications = "api/v1/notifications"
    public static let readNotifications = "api/v1/notifications/read"

    // Sync
    public static let changes = "api/v1/changes"
    public static let changesWait = "api/v1/changes/wait"

    // Uploads
    public static let uploads = "api/v1/uploads"
    public static func upload(_ id: UUID) -> String { "api/v1/uploads/\(id.uuidString)" }
    public static func uploadChunk(_ id: UUID, _ index: Int) -> String {
        "api/v1/uploads/\(id.uuidString)/chunks/\(index)"
    }

    public static func commitUpload(_ id: UUID) -> String { "api/v1/uploads/\(id.uuidString)/commit" }

    // Sharing
    public static func itemLinks(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/links" }
    public static func itemSharing(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/sharing" }
    public static func shareFolder(_ id: UUID) -> String { "api/v1/items/\(id.uuidString)/share" }
    public static let links = "api/v1/links"
    public static func link(_ id: UUID) -> String { "api/v1/links/\(id.uuidString)" }
    public static func spaceMember(_ space: UUID, _ user: UUID) -> String {
        "api/v1/spaces/\(space.uuidString)/members/\(user.uuidString)"
    }

    // Trash
    public static let trash = "api/v1/trash"
    public static func restoreTrash(_ id: UUID) -> String { "api/v1/trash/\(id.uuidString)/restore" }

    // Admin
    public static let adminUsers = "api/v1/admin/users"
    public static func adminUser(_ id: UUID) -> String { "api/v1/admin/users/\(id.uuidString)" }
    public static func adminSetPassword(_ id: UUID) -> String {
        "api/v1/admin/users/\(id.uuidString)/password"
    }

    public static func adminResetInvite(_ id: UUID) -> String {
        "api/v1/admin/users/\(id.uuidString)/invite"
    }

    public static let adminStorage = "api/v1/admin/storage"
    public static let adminLinks = "api/v1/admin/links"
    public static let adminHealth = "api/v1/admin/health"

    // Web pages the apps open
    public static func webItem(_ id: UUID) -> String { "item/\(id.uuidString)" }
    public static func sharePage(_ token: String) -> String { "files/\(token)" }
}
