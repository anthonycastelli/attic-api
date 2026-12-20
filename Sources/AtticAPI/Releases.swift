import Foundation

/// A released version of the Attic server, as the server last read it from its GitHub
/// releases. Carried in `ServerInfo.latestRelease`.
public struct ServerRelease: Codable, Sendable, Hashable {
    /// Like `0.2.6`, without the tag's `v`.
    public var version: String
    /// The release's page on GitHub, with its notes.
    public var url: URL?
    public var publishedAt: Date?

    public init(version: String, url: URL? = nil, publishedAt: Date? = nil) {
        self.version = version
        self.url = url
        self.publishedAt = publishedAt
    }

    /// Where an admin installs an update in the server's web app, from its base address.
    public static let updatePagePath = "server/update"
}

/// A release version such as `0.2.5`, `v0.2.5` or `1.0.0-beta.2`, compared part by part.
/// A pre-release sorts before the release of the same numbers. Anything else, such as a
/// development build's `dev`, isn't a version and is never older or newer than one.
public struct ReleaseVersion: Comparable, Hashable, Sendable, CustomStringConvertible {
    public var numbers: [Int]
    /// The part after `-`, if any.
    public var preRelease: String?

    public init?(_ text: String) {
        var text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("v") || text.hasPrefix("V") { text.removeFirst() }
        // Build metadata (`+abc`) doesn't count.
        if let plus = text.firstIndex(of: "+") { text = String(text[..<plus]) }
        var core = text
        var preRelease: String?
        if let dash = text.firstIndex(of: "-") {
            core = String(text[..<dash])
            preRelease = String(text[text.index(after: dash)...])
            if preRelease?.isEmpty == true { return nil }
        }
        let parts = core.split(separator: ".", omittingEmptySubsequences: false)
        guard (1 ... 4).contains(parts.count) else { return nil }
        var numbers: [Int] = []
        for part in parts {
            guard !part.isEmpty, part.allSatisfy(\.isASCII), let number = Int(part), number >= 0 else { return nil }
            numbers.append(number)
        }
        self.numbers = numbers
        self.preRelease = preRelease
    }

    public var description: String {
        self.numbers.map(String.init).joined(separator: ".") + (self.preRelease.map { "-" + $0 } ?? "")
    }

    public static func < (lhs: ReleaseVersion, rhs: ReleaseVersion) -> Bool {
        let count = max(lhs.numbers.count, rhs.numbers.count)
        for index in 0 ..< count {
            let left = index < lhs.numbers.count ? lhs.numbers[index] : 0
            let right = index < rhs.numbers.count ? rhs.numbers[index] : 0
            if left != right { return left < right }
        }
        switch (lhs.preRelease, rhs.preRelease) {
        case (nil, nil), (nil, _): return false
        case (_, nil): return true
        case let (left?, right?): return left.compare(right, options: .numeric) == .orderedAscending
        }
    }

    public static func == (lhs: ReleaseVersion, rhs: ReleaseVersion) -> Bool {
        !(lhs < rhs) && !(rhs < lhs)
    }

    public func hash(into hasher: inout Hasher) {
        var numbers = self.numbers
        while numbers.last == 0 { numbers.removeLast() }
        hasher.combine(numbers)
        hasher.combine(self.preRelease)
    }

    /// Whether `latest` is a newer version than `current`. False when either isn't a
    /// version, so a development build never asks to be updated.
    public static func isNewer(_ latest: String, than current: String) -> Bool {
        guard let latest = ReleaseVersion(latest), let current = ReleaseVersion(current) else { return false }
        return current < latest
    }
}

extension ServerInfo {
    /// Whether the server knows of a newer release of itself than the one it runs.
    public var hasUpdate: Bool {
        guard let latest = self.latestRelease else { return false }
        return ReleaseVersion.isNewer(latest.version, than: self.version)
    }
}
