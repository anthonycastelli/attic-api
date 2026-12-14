import Foundation

/// `GET /me/storage`: where the caller's space went, to help free some.
///
/// Everything counts what's in folders the caller owns, which is what their quota counts:
/// files, the trash and kept versions. Shared folders count toward their owner.
public struct SpaceReport: Codable, Sendable {
    public var usedBytes: Int64
    /// `nil` when there's no quota.
    public var quotaBytes: Int64?
    /// Live files by kind, largest first. Empty kinds are left out.
    public var categories: [StorageCategory]
    /// Earlier versions kept of files that changed.
    public var versionsBytes: Int64
    /// What's in the trash, waiting to be emptied.
    public var trashBytes: Int64
    /// The largest files, largest first.
    public var largest: [StorageFile]
    /// Files with the same content in more than one place, most space first.
    public var duplicates: [DuplicateGroup]
    /// Videos nobody changed in over a year, largest first.
    public var oldVideos: [StorageFile]

    public init(
        usedBytes: Int64,
        quotaBytes: Int64?,
        categories: [StorageCategory],
        versionsBytes: Int64,
        trashBytes: Int64,
        largest: [StorageFile],
        duplicates: [DuplicateGroup],
        oldVideos: [StorageFile],
    ) {
        self.usedBytes = usedBytes
        self.quotaBytes = quotaBytes
        self.categories = categories
        self.versionsBytes = versionsBytes
        self.trashBytes = trashBytes
        self.largest = largest
        self.duplicates = duplicates
        self.oldVideos = oldVideos
    }

    /// Duplicates' extra copies: what deleting all but one of each would free.
    public var duplicateBytes: Int64 { self.duplicates.reduce(0) { $0 + $1.extraBytes } }
}

public struct StorageCategory: Codable, Sendable, Hashable, Identifiable {
    public enum Kind: String, Codable, Sendable, CaseIterable {
        case photos
        case videos
        case music
        case documents
        case archives
        case other
    }

    public var kind: Kind
    public var bytes: Int64
    public var count: Int

    public var id: Kind { self.kind }

    public init(kind: Kind, bytes: Int64, count: Int) {
        self.kind = kind
        self.bytes = bytes
        self.count = count
    }

    /// The kind of a file, by its extension.
    public static func kind(of name: String) -> Kind {
        let ext = (name as NSString).pathExtension.lowercased()
        switch ext {
        case "jpg", "jpeg", "png", "heic", "heif", "gif", "webp", "tif", "tiff", "bmp", "raw", "dng", "cr2", "cr3",
             "nef", "arw", "orf", "rw2", "raf", "svg":
            return .photos
        case "mov", "mp4", "m4v", "avi", "mkv", "webm", "mts", "m2ts", "3gp", "wmv", "mpg", "mpeg":
            return .videos
        case "mp3", "m4a", "aac", "wav", "aif", "aiff", "flac", "alac", "ogg", "opus", "wma":
            return .music
        case "pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "pages", "numbers", "key", "txt", "md", "rtf",
             "odt", "ods", "odp", "csv", "epub":
            return .documents
        case "zip", "gz", "tgz", "bz2", "xz", "7z", "rar", "tar", "dmg", "iso", "pkg":
            return .archives
        default:
            return .other
        }
    }
}

/// A file in the report, with where it is.
public struct StorageFile: Codable, Sendable, Hashable, Identifiable {
    public var item: ItemDTO
    /// The folders above it, from the top of Attic, like `Photos/2019`. Empty at the top.
    public var folder: String

    public var id: UUID { self.item.id }

    public init(item: ItemDTO, folder: String) {
        self.item = item
        self.folder = folder
    }
}

/// Copies of one file's content.
public struct DuplicateGroup: Codable, Sendable, Hashable, Identifiable {
    /// The oldest copy first: the one to keep, most likely.
    public var files: [StorageFile]

    public var id: UUID { self.files.first?.id ?? UUID() }
    public var size: Int64 { self.files.first?.item.size ?? 0 }
    /// What the copies past the first take up.
    public var extraBytes: Int64 { self.size * Int64(max(0, self.files.count - 1)) }

    public init(files: [StorageFile]) {
        self.files = files
    }
}
