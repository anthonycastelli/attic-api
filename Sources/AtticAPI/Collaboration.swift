import Foundation

// MARK: - Comments

/// A comment on a file or folder, from `GET items/:id/comments`, oldest first.
public struct CommentDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var itemID: UUID
    public var authorName: String
    public var authorUsername: String
    public var body: String
    public var createdAt: Date
    /// The person asking wrote it, so they can delete it. The item's owner can too.
    public var canDelete: Bool

    public init(
        id: UUID,
        itemID: UUID,
        authorName: String,
        authorUsername: String,
        body: String,
        createdAt: Date,
        canDelete: Bool,
    ) {
        self.id = id
        self.itemID = itemID
        self.authorName = authorName
        self.authorUsername = authorUsername
        self.body = body
        self.createdAt = createdAt
        self.canDelete = canDelete
    }
}

/// `POST items/:id/comments`. `@username` in the body notifies that person if they can
/// see the item.
public struct CreateCommentRequest: Codable, Sendable {
    public var body: String

    public init(body: String) {
        self.body = body
    }

    /// The most a comment can hold.
    public static let maxLength = 4000
}

// MARK: - Notifications

/// Something that happened that the person may want to know about.
public struct NotificationDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var kind: Kind
    /// Ready to show: "Sam added 12 files to Family".
    public var text: String
    /// The file or folder it's about, to open. `nil` once it's gone.
    public var itemID: UUID?
    public var itemName: String?
    /// Where the item is, as this person sees it, ending with the item itself:
    /// "My Attic/Projects/Traps_01". `nil` once it's gone, or from older servers.
    public var itemPath: String?
    public var actorName: String?
    /// How many things it covers: several uploads in a row become one notification.
    public var count: Int
    public var createdAt: Date
    public var readAt: Date?

    public init(
        id: UUID,
        kind: Kind,
        text: String,
        itemID: UUID?,
        itemName: String?,
        actorName: String?,
        count: Int,
        createdAt: Date,
        readAt: Date?,
        itemPath: String? = nil,
    ) {
        self.id = id
        self.kind = kind
        self.text = text
        self.itemID = itemID
        self.itemName = itemName
        self.itemPath = itemPath
        self.actorName = actorName
        self.count = count
        self.createdAt = createdAt
        self.readAt = readAt
    }

    /// Open-ended so newer servers can add kinds; apps show `text` for any kind.
    public struct Kind: RawRepresentable, Hashable, Sendable, Codable {
        public var rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public init(from decoder: any Decoder) throws {
            self.rawValue = try decoder.singleValueContainer().decode(String.self)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(self.rawValue)
        }

        /// Someone else added files to a shared folder.
        public static let added = Kind(rawValue: "added")
        /// Someone commented on your file.
        public static let comment = Kind(rawValue: "comment")
        /// Someone mentioned you in a comment.
        public static let mention = Kind(rawValue: "mention")
        /// Files arrived through your file request.
        public static let fileRequest = Kind(rawValue: "file-request")
    }
}

/// `GET notifications`: newest first.
public struct NotificationsPage: Codable, Sendable {
    public var notifications: [NotificationDTO]
    public var unreadCount: Int

    public init(notifications: [NotificationDTO], unreadCount: Int) {
        self.notifications = notifications
        self.unreadCount = unreadCount
    }
}

/// `POST notifications/read`: marks these read, or every one when `ids` is `nil`.
public struct ReadNotificationsRequest: Codable, Sendable {
    public var ids: [UUID]?

    public init(ids: [UUID]? = nil) {
        self.ids = ids
    }
}
