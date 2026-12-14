import Foundation

/// How big a thumbnail to draw, by its longest side.
public enum ThumbnailSize: String, Codable, Sendable, CaseIterable {
    /// 256 pixels: list rows, Finder icons, grid tiles.
    case small
    /// 1024 pixels: a large tile or a quick preview before the file downloads.
    case large

    public var pixels: Int {
        switch self {
        case .small: 256
        case .large: 1024
        }
    }
}

/// `POST items/:id/rewind`: put a folder back as it was at `date`.
public struct RewindRequest: Codable, Sendable, Hashable {
    public var date: Date
    /// Only work out what would change, and change nothing.
    public var dryRun: Bool

    public init(date: Date, dryRun: Bool) {
        self.date = date
        self.dryRun = dryRun
    }
}

/// What a rewind changes (or, for a dry run, would change), each list by path inside the
/// folder.
public struct RewindPlan: Codable, Sendable, Hashable {
    public var date: Date
    /// Deleted after `date`: back from the trash.
    public var restored: [RewindEntry]
    /// Edited after `date`: back to the version they had then. Today's content stays
    /// as a version, so this can be undone.
    public var reverted: [RewindEntry]
    /// Added after `date`: moved to the trash, not deleted for good.
    public var removed: [RewindEntry]
    /// Changed after `date` but can't be put back, because the version or the trashed
    /// item from then is gone.
    public var skipped: [RewindEntry]
    /// Whether the changes were made; false for a dry run.
    public var applied: Bool

    public init(
        date: Date,
        restored: [RewindEntry],
        reverted: [RewindEntry],
        removed: [RewindEntry],
        skipped: [RewindEntry],
        applied: Bool,
    ) {
        self.date = date
        self.restored = restored
        self.reverted = reverted
        self.removed = removed
        self.skipped = skipped
        self.applied = applied
    }

    public var isEmpty: Bool {
        self.restored.isEmpty && self.reverted.isEmpty && self.removed.isEmpty
    }
}

public struct RewindEntry: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    /// The item's path inside the rewound folder, such as `Taxes/2026/receipt.pdf`.
    public var path: String
    public var kind: ItemKind

    public init(id: UUID, path: String, kind: ItemKind) {
        self.id = id
        self.path = path
        self.kind = kind
    }
}
