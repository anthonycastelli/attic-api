import Foundation

/// What an item is on disk.
public enum ItemKind: String, Codable, Sendable, CaseIterable {
    case file
    case folder
    case symlink
}

/// What the caller may do with an item. The File Provider extension maps these to
/// `NSFileProviderItemCapabilities`, so Finder greys out what isn't allowed.
public struct ItemCapabilities: Codable, Sendable, Hashable {
    public var canRead: Bool
    public var canWrite: Bool
    public var canRename: Bool
    public var canDelete: Bool
    public var canShare: Bool

    public init(canRead: Bool, canWrite: Bool, canRename: Bool, canDelete: Bool, canShare: Bool) {
        self.canRead = canRead
        self.canWrite = canWrite
        self.canRename = canRename
        self.canDelete = canDelete
        self.canShare = canShare
    }

    public static let all = ItemCapabilities(
        canRead: true,
        canWrite: true,
        canRename: true,
        canDelete: true,
        canShare: true,
    )
    public static let readOnly = ItemCapabilities(
        canRead: true,
        canWrite: false,
        canRename: false,
        canDelete: false,
        canShare: false,
    )
}

/// One file or folder as the apps see it.
///
/// `id` never changes on rename or move and maps directly to
/// `NSFileProviderItemIdentifier`. The two version counters map to
/// `NSFileProviderItemVersion`: `contentVersion` changes when bytes change,
/// `metadataVersion` on rename, move or attribute change.
public struct ItemDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    /// `nil` only for the caller's own root folder. A shared folder's root reports the
    /// caller's root as its parent, because shared folders appear inside each member's Attic.
    public var parentID: UUID?
    public var spaceID: UUID
    public var name: String
    public var kind: ItemKind
    public var size: Int64
    public var contentVersion: Int64
    public var metadataVersion: Int64
    public var contentHash: String?
    public var createdAt: Date
    public var modifiedAt: Date
    public var capabilities: ItemCapabilities
    /// The item is a shared folder root, or inside one.
    public var isShared: Bool
    /// The item has at least one active share link.
    public var hasActiveLink: Bool
    /// In search results that matched words inside the file: a short passage around the
    /// match. `nil` everywhere else, and from servers without content search.
    public var snippet: String?
    /// Starred by the person asking. Missing from servers without stars.
    public var isStarred: Bool?

    public init(
        id: UUID,
        parentID: UUID?,
        spaceID: UUID,
        name: String,
        kind: ItemKind,
        size: Int64,
        contentVersion: Int64,
        metadataVersion: Int64,
        contentHash: String?,
        createdAt: Date,
        modifiedAt: Date,
        capabilities: ItemCapabilities,
        isShared: Bool,
        hasActiveLink: Bool,
        snippet: String? = nil,
        isStarred: Bool? = nil,
    ) {
        self.id = id
        self.parentID = parentID
        self.spaceID = spaceID
        self.name = name
        self.kind = kind
        self.size = size
        self.contentVersion = contentVersion
        self.metadataVersion = metadataVersion
        self.contentHash = contentHash
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.capabilities = capabilities
        self.isShared = isShared
        self.hasActiveLink = hasActiveLink
        self.snippet = snippet
        self.isStarred = isStarred
    }
}

/// One page of a folder's children.
public struct ChildrenPage: Codable, Sendable {
    public var items: [ItemDTO]
    /// Pass back as `cursor` for the next page; `nil` on the last page.
    public var nextCursor: String?

    public init(items: [ItemDTO], nextCursor: String?) {
        self.items = items
        self.nextCursor = nextCursor
    }
}

/// `POST /items`: creates a folder. Files are created through uploads.
public struct CreateFolderRequest: Codable, Sendable {
    public var parentID: UUID
    public var name: String

    public init(parentID: UUID, name: String) {
        self.parentID = parentID
        self.name = name
    }
}

/// `PATCH /items/{id}`: rename, move or both. The write carries the version it was based
/// on; if the server's is newer the request fails with 409 and the server's item.
public struct UpdateItemRequest: Codable, Sendable {
    public var name: String?
    public var parentID: UUID?
    public var baseMetadataVersion: Int64?

    public init(name: String? = nil, parentID: UUID? = nil, baseMetadataVersion: Int64? = nil) {
        self.name = name
        self.parentID = parentID
        self.baseMetadataVersion = baseMetadataVersion
    }
}

/// A previous version of a file's content.
public struct VersionDTO: Codable, Sendable, Hashable {
    public var contentVersion: Int64
    public var size: Int64
    public var contentHash: String?
    public var createdAt: Date

    public init(contentVersion: Int64, size: Int64, contentHash: String?, createdAt: Date) {
        self.contentVersion = contentVersion
        self.size = size
        self.contentHash = contentHash
        self.createdAt = createdAt
    }
}

/// An item in the trash, with where it came from.
public struct TrashEntryDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var name: String
    public var kind: ItemKind
    public var size: Int64
    public var originalParentID: UUID?
    public var deletedAt: Date

    public init(
        id: UUID,
        name: String,
        kind: ItemKind,
        size: Int64,
        originalParentID: UUID?,
        deletedAt: Date,
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.size = size
        self.originalParentID = originalParentID
        self.deletedAt = deletedAt
    }
}

/// Rules every client and the server apply to a file or folder name.
public enum ItemName {
    /// At most 255 bytes of UTF-8, as on every file system Attic runs on.
    public static let maxBytes = 255

    /// Names the watcher never syncs: Finder, Windows and Office litter.
    public static func isIgnored(_ name: String) -> Bool {
        name == ".DS_Store" || name.hasPrefix("._") || name == "Thumbs.db" || name.hasPrefix("~$")
            || name == ".TemporaryItems" || name == ".attic"
    }

    /// Whether a name is safe to use as one path component.
    public static func isValid(_ name: String) -> Bool {
        !name.isEmpty && name != "." && name != ".." && !name.contains("/") && !name.contains("\0")
            && name.utf8.count <= self.maxBytes
    }

    /// "Report.docx" → "Report (Dad's MacBook Air conflicted copy).docx"
    public static func conflictedCopy(of name: String, device: String) -> String {
        let suffix = " (\(device) conflicted copy)"
        guard let dot = name.lastIndex(of: "."), dot != name.startIndex else { return name + suffix }
        return String(name[..<dot]) + suffix + String(name[dot...])
    }
}
