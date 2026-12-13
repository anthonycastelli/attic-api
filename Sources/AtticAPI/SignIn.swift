import Foundation

/// Ways to sign in besides a username and password.
public enum SignInProvider: String, Codable, Sendable, CaseIterable, Hashable {
    case apple
    case google
}

/// A Google or Apple account connected to an Attic account.
public struct IdentityDTO: Codable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var provider: SignInProvider
    /// The email the provider reported when it was connected, if any. For Apple this can be
    /// a private relay address.
    public var email: String?
    public var createdAt: Date
    public var lastUsedAt: Date?

    public init(id: UUID, provider: SignInProvider, email: String?, createdAt: Date, lastUsedAt: Date?) {
        self.id = id
        self.provider = provider
        self.email = email
        self.createdAt = createdAt
        self.lastUsedAt = lastUsedAt
    }
}

/// `POST /api/v1/auth/apple`: signs in with the identity token from the system's
/// Sign in with Apple sheet.
public struct AppleSignInRequest: Codable, Sendable {
    public var identityToken: String
    /// The raw nonce the app generated; the token carries its SHA-256.
    public var nonce: String
    public var deviceName: String
    public var platform: DevicePlatform
    /// Six-digit TOTP code, when two-factor is on.
    public var totpCode: String?

    public init(identityToken: String, nonce: String, deviceName: String, platform: DevicePlatform, totpCode: String? = nil) {
        self.identityToken = identityToken
        self.nonce = nonce
        self.deviceName = deviceName
        self.platform = platform
        self.totpCode = totpCode
    }
}

/// `POST /api/v1/me/identities/apple`: connects an Apple ID to the signed-in account.
public struct LinkAppleRequest: Codable, Sendable {
    public var identityToken: String
    public var nonce: String

    public init(identityToken: String, nonce: String) {
        self.identityToken = identityToken
        self.nonce = nonce
    }
}

/// `POST /api/v1/auth/exchange`: trades the one-time code a browser sign-in handed back to
/// the app (`attic://auth?code=…`) for tokens. The verifier proves this app started it.
public struct ExchangeCodeRequest: Codable, Sendable {
    public var code: String
    public var codeVerifier: String
    public var deviceName: String
    public var platform: DevicePlatform
    public var totpCode: String?

    public init(code: String, codeVerifier: String, deviceName: String, platform: DevicePlatform, totpCode: String? = nil) {
        self.code = code
        self.codeVerifier = codeVerifier
        self.deviceName = deviceName
        self.platform = platform
        self.totpCode = totpCode
    }
}

/// Answer to `POST /api/v1/me/identities/google/start`: a one-time address to open in a
/// browser sheet that connects a Google account to the signed-in one.
public struct BrowserSignInStart: Codable, Sendable {
    public var url: URL

    public init(url: URL) {
        self.url = url
    }
}

/// Builds the addresses the apps open to sign in with Google or a passkey.
public enum BrowserSignIn {
    /// The app's callback: `attic://auth?code=…`, `attic://auth?linked=google` or
    /// `attic://auth?error=…`.
    public static let callbackScheme = "attic"
    public static let callbackHost = "auth"

    /// The page that signs in with a passkey and hands the app a code, like Google's. The
    /// passkey stands in for the two-factor code, so the exchange needs none.
    public static func passkeyURL(base: URL, codeChallenge: String) -> URL {
        var url = base.appending(path: "login/passkey")
        url.append(queryItems: [
            URLQueryItem(name: "intent", value: "app"),
            URLQueryItem(name: "code_challenge", value: codeChallenge),
        ])
        return url
    }

    public static func startURL(base: URL, provider: SignInProvider, codeChallenge: String) -> URL {
        var url = base.appending(path: "auth/\(provider.rawValue)/start")
        url.append(queryItems: [
            URLQueryItem(name: "intent", value: "app"),
            URLQueryItem(name: "code_challenge", value: codeChallenge),
        ])
        return url
    }
}
