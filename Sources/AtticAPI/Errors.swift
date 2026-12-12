import Foundation

/// Machine-readable error codes. Every non-2xx API response carries an `APIErrorBody`.
public enum APIErrorCode: String, Codable, Sendable {
    case badRequest = "bad_request"
    case invalidName = "invalid_name"
    case nameTaken = "name_taken"
    case notAuthenticated = "not_authenticated"
    case twoFactorRequired = "two_factor_required"
    /// The Google or Apple account isn't connected to any Attic account yet.
    case identityNotLinked = "identity_not_linked"
    case forbidden
    case notFound = "not_found"
    /// The write was based on an old version. `item` holds the server's.
    case versionConflict = "version_conflict"
    /// The client's sync anchor is older than the compacted change log.
    case anchorExpired = "anchor_expired"
    case quotaExceeded = "quota_exceeded"
    /// The NAS volume is below its free-space reserve.
    case volumeFull = "volume_full"
    case hashMismatch = "hash_mismatch"
    case uploadIncomplete = "upload_incomplete"
    case rateLimited = "rate_limited"
    case linksDisabled = "links_disabled"
    case passwordRequired = "password_required"
    case internalError = "internal_error"
}

public struct APIErrorBody: Codable, Sendable, Error {
    public var error: APIErrorCode
    public var reason: String
    public var item: ItemDTO?

    public init(error: APIErrorCode, reason: String, item: ItemDTO? = nil) {
        self.error = error
        self.reason = reason
        self.item = item
    }
}

/// The JSON settings both sides use, so dates round-trip exactly.
public enum AtticJSON {
    public static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            try container.encode(Self.format(date))
        }
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }

    public static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            guard let date = Self.parse(string) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Expected an ISO 8601 date, got \(string)",
                )
            }
            return date
        }
        return decoder
    }

    /// ISO 8601 with milliseconds, in UTC.
    public static func format(_ date: Date) -> String {
        date.formatted(Date.ISO8601FormatStyle(includingFractionalSeconds: true))
    }

    public static func parse(_ string: String) -> Date? {
        if let date = try? Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(string) {
            return date
        }
        return try? Date.ISO8601FormatStyle().parse(string)
    }
}
