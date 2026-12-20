import AtticAPI
import Foundation
import Testing

struct ItemNameTests {
    @Test func rejectsUnsafeNames() {
        #expect(!ItemName.isValid(""))
        #expect(!ItemName.isValid(".."))
        #expect(!ItemName.isValid("a/b"))
        #expect(!ItemName.isValid("a\0b"))
        #expect(!ItemName.isValid(String(repeating: "é", count: 128)))
        #expect(ItemName.isValid("Report.docx"))
    }

    @Test func ignoresSystemLitter() {
        for name in [".DS_Store", "._Report.docx", "Thumbs.db", "~$Report.docx", ".TemporaryItems"] {
            #expect(ItemName.isIgnored(name))
        }
        #expect(!ItemName.isIgnored("Report.docx"))
    }

    @Test func namesConflictedCopies() {
        #expect(
            ItemName.conflictedCopy(of: "Report.docx", device: "Dad's MacBook")
                == "Report (Dad's MacBook conflicted copy).docx",
        )
        #expect(ItemName.conflictedCopy(of: "Notes", device: "iPhone") == "Notes (iPhone conflicted copy)")
        #expect(ItemName.conflictedCopy(of: ".env", device: "Mac") == ".env (Mac conflicted copy)")
    }
}

struct QuotaTests {
    @Test func levels() {
        #expect(QuotaLevel(fraction: nil) == .normal)
        #expect(QuotaLevel(fraction: 0.5) == .normal)
        #expect(QuotaLevel(fraction: 0.8) == .warning)
        #expect(QuotaLevel(fraction: 0.96) == .critical)
        #expect(QuotaLevel(fraction: 1) == .full)
    }

    @Test func chunkCounts() {
        let chunk = UploadSessionDTO.defaultChunkSize
        #expect(UploadSessionDTO.chunkCount(for: 0) == 1)
        #expect(UploadSessionDTO.chunkCount(for: Int64(chunk)) == 1)
        #expect(UploadSessionDTO.chunkCount(for: Int64(chunk) + 1) == 2)
    }
}

struct CodingTests {
    @Test func datesRoundTripWithMilliseconds() throws {
        let date = Date(timeIntervalSince1970: 1_765_500_000.123)
        let info = VersionDTO(contentVersion: 3, size: 10, contentHash: nil, createdAt: date)
        let data = try AtticJSON.makeEncoder().encode(info)
        let decoded = try AtticJSON.makeDecoder().decode(VersionDTO.self, from: data)
        #expect(abs(decoded.createdAt.timeIntervalSince(date)) < 0.001)
    }

    @Test func inviteLinkRoundTrips() throws {
        let link = InviteLink(server: try #require(URL(string: "https://attic.local:8443")), code: "ABCD-EFGH")
        #expect(InviteLink(url: link.url) == link)
        #expect(link.webURL.absoluteString == "https://attic.local:8443/join/ABCD-EFGH")
        #expect(InviteLink(url: link.webURL) == link)
        #expect(InviteLink(url: try #require(URL(string: "https://attic.local:8443/files/abc"))) == nil)
    }

    @Test func serverInfoFromAnOlderServerHasNoSignInProviders() throws {
        let json = #"{"serverID":"39A04BCA-C7F5-4CFF-98A1-F7EA86E22E01","name":"Attic","version":"0.1.0","apiVersion":1,"publicLinksEnabled":true,"mcpEnabled":true}"#
        let info = try AtticJSON.makeDecoder().decode(ServerInfo.self, from: Data(json.utf8))
        #expect(info.signInProviders == nil)
    }

    @Test func browserSignInStartsAtTheProvidersPath() throws {
        let url = BrowserSignIn.startURL(base: try #require(URL(string: "https://files.example.com")), provider: .google, codeChallenge: "abc")
        #expect(url.absoluteString == "https://files.example.com/auth/google/start?intent=app&code_challenge=abc")
    }
}

@Test func releaseVersionsCompare() {
    #expect(ReleaseVersion.isNewer("0.2.10", than: "0.2.9"))
    #expect(ReleaseVersion.isNewer("v1.0.0", than: "0.9.9"))
    #expect(ReleaseVersion.isNewer("1.0.0", than: "1.0.0-beta.2"))
    #expect(ReleaseVersion.isNewer("1.0.0-beta.10", than: "1.0.0-beta.2"))
    #expect(!ReleaseVersion.isNewer("0.2.5", than: "0.2.5"))
    #expect(!ReleaseVersion.isNewer("0.2.4", than: "0.2.5"))
    #expect(!ReleaseVersion.isNewer("0.2.6", than: "dev"))
    #expect(ReleaseVersion("0.2") == ReleaseVersion("0.2.0"))
    #expect(ReleaseVersion("0.2.x") == nil)
}

@Test func serverInfoWithoutLatestReleaseDecodes() throws {
    let json = #"{"serverID":"8C9F0B3E-4C1A-4D1E-9F57-2B7A3E5D6C11","name":"Home","version":"0.2.5","apiVersion":1,"publicLinksEnabled":true,"mcpEnabled":false}"#
    let info = try JSONDecoder().decode(ServerInfo.self, from: Data(json.utf8))
    #expect(info.latestRelease == nil)
    #expect(!info.hasUpdate)
    var newer = info
    newer.latestRelease = ServerRelease(version: "0.2.6")
    #expect(newer.hasUpdate)
}
