import Foundation

/// `GET /changes?since=` — everything that changed after the client's anchor in any
/// space the caller can see. The anchor is the server's global change sequence number.
public struct ChangesResponse: Codable, Sendable {
    public var items: [ItemDTO]
    public var deletedIDs: [UUID]
    /// The new anchor: pass it as `since` next time.
    public var anchor: Int64
    /// More changes are waiting; ask again straight away.
    public var hasMore: Bool

    public init(items: [ItemDTO], deletedIDs: [UUID], anchor: Int64, hasMore: Bool) {
        self.items = items
        self.deletedIDs = deletedIDs
        self.anchor = anchor
        self.hasMore = hasMore
    }
}

/// `GET /changes/wait` — returns as soon as something changes after `since`, or after the
/// timeout with `changed == false`.
public struct ChangesWaitResponse: Codable, Sendable {
    public var changed: Bool
    public var anchor: Int64

    public init(changed: Bool, anchor: Int64) {
        self.changed = changed
        self.anchor = anchor
    }
}

// MARK: - Uploads

/// `POST /uploads` declares the whole upload up front, so the server can refuse it for
/// quota before a byte is sent.
public struct CreateUploadRequest: Codable, Sendable {
    /// Replace this file's content. Set either `itemID`, or `parentID` and `name`.
    public var itemID: UUID?
    public var parentID: UUID?
    public var name: String?
    public var size: Int64
    /// Lowercase hex SHA-256 of the whole file.
    public var sha256: String
    /// The content version the edit was based on, for an existing item.
    public var baseContentVersion: Int64?

    public init(
        itemID: UUID? = nil,
        parentID: UUID? = nil,
        name: String? = nil,
        size: Int64,
        sha256: String,
        baseContentVersion: Int64? = nil,
    ) {
        self.itemID = itemID
        self.parentID = parentID
        self.name = name
        self.size = size
        self.sha256 = sha256
        self.baseContentVersion = baseContentVersion
    }
}

public struct UploadSessionDTO: Codable, Sendable {
    public var id: UUID
    public var chunkSize: Int
    public var chunkCount: Int
    /// Chunks the server already has, so a resumed upload skips them.
    public var receivedChunks: [Int]
    public var expiresAt: Date

    public init(id: UUID, chunkSize: Int, chunkCount: Int, receivedChunks: [Int], expiresAt: Date) {
        self.id = id
        self.chunkSize = chunkSize
        self.chunkCount = chunkCount
        self.receivedChunks = receivedChunks
        self.expiresAt = expiresAt
    }

    /// 8 MB, which also stays under Cloudflare's per-request body limit.
    public static let defaultChunkSize = 8 * 1024 * 1024

    public static func chunkCount(for size: Int64, chunkSize: Int = defaultChunkSize) -> Int {
        max(1, Int((size + Int64(chunkSize) - 1) / Int64(chunkSize)))
    }
}
