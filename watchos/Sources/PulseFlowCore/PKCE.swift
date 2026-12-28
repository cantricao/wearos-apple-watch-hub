import Foundation

/// Pure-Swift SHA-256 and RFC 7636 PKCE helper so `swift test` works cleanly
/// on both Linux (where CryptoKit is unavailable) and Apple platforms.
public enum PKCEHelper {
    public static func challengeS256(for codeVerifier: String) -> String {
        let digest = sha256(Array(codeVerifier.utf8))
        return base64URLEncode(Data(digest))
    }

    public static func base64URLEncode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private static let k: [UInt32] = [
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
        0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
        0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
        0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
        0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
        0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
    ]

    private static func rotr(_ x: UInt32, _ n: UInt32) -> UInt32 {
        (x >> n) | (x << (32 - n))
    }

    static func sha256(_ message: [UInt8]) -> [UInt8] {
        var bytes = message
        let bitLen = UInt64(bytes.count) * 8
        bytes.append(0x80)
        while (bytes.count % 64) != 56 {
            bytes.append(0x00)
        }
        for shift in stride(from: 56, through: 0, by: -8) {
            bytes.append(UInt8((bitLen >> UInt64(shift)) & 0xFF))
        }

        var h0: UInt32 = 0x6a09e667
        var h1: UInt32 = 0xbb67ae85
        var h2: UInt32 = 0x3c6ef372
        var h3: UInt32 = 0xa54ff53a
        var h4: UInt32 = 0x510e527f
        var h5: UInt32 = 0x9b05688c
        var h6: UInt32 = 0x1f83d9ab
        var h7: UInt32 = 0x5be0cd19

        for chunkStart in stride(from: 0, to: bytes.count, by: 64) {
            var w = [UInt32](repeating: 0, count: 64)
            for i in 0..<16 {
                let b = chunkStart + i * 4
                w[i] = (UInt32(bytes[b]) << 24)
                    | (UInt32(bytes[b + 1]) << 16)
                    | (UInt32(bytes[b + 2]) << 8)
                    | UInt32(bytes[b + 3])
            }
            for i in 16..<64 {
                let s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3)
                let s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10)
                w[i] = w[i - 16] &+ s0 &+ w[i - 7] &+ s1
            }

            var a = h0, b = h1, c = h2, d = h3
            var e = h4, f = h5, g = h6, h = h7

            for i in 0..<64 {
                let s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)
                let ch = (e & f) ^ ((~e) & g)
                let temp1 = h &+ s1 &+ ch &+ k[i] &+ w[i]
                let s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)
                let maj = (a & b) ^ (a & c) ^ (b & c)
                let temp2 = s0 &+ maj

                h = g; g = f; f = e; e = d &+ temp1
                d = c; c = b; b = a; a = temp1 &+ temp2
            }

            h0 = h0 &+ a; h1 = h1 &+ b; h2 = h2 &+ c; h3 = h3 &+ d
            h4 = h4 &+ e; h5 = h5 &+ f; h6 = h6 &+ g; h7 = h7 &+ h
        }

        var out: [UInt8] = []
        out.reserveCapacity(32)
        for word: UInt32 in [h0, h1, h2, h3, h4, h5, h6, h7] {
            out.append(UInt8((word >> 24) & 0xFF))
            out.append(UInt8((word >> 16) & 0xFF))
            out.append(UInt8((word >> 8) & 0xFF))
            out.append(UInt8(word & 0xFF))
        }
        return out
    }
}

public struct OAuthConfig: Equatable, Sendable {
    public let authorizationEndpoint: String
    public let clientId: String
    public let redirectUri: String
    public let scope: String

    public init(
        authorizationEndpoint: String = "https://example.com/oauth2/authorize",
        clientId: String = "pulseflow-watch-sample",
        redirectUri: String = "pulseflow://oauth/callback",
        scope: String = "wellness.read"
    ) {
        self.authorizationEndpoint = authorizationEndpoint
        self.clientId = clientId
        self.redirectUri = redirectUri
        self.scope = scope
    }

    public func buildAuthorizationURLString(codeVerifier: String, state: String) -> String {
        let challenge = PKCEHelper.challengeS256(for: codeVerifier)
        return "\(authorizationEndpoint)?response_type=code&client_id=\(clientId)&redirect_uri=\(redirectUri)&scope=\(scope)&code_challenge=\(challenge)&code_challenge_method=S256&state=\(state)"
    }
}

public struct AuthSessionState: Equatable, Sendable {
    public var isSignedIn: Bool
    public var accountLabel: String?
    public var statusMessage: String

    public init(
        isSignedIn: Bool = false,
        accountLabel: String? = nil,
        statusMessage: String = "Not connected"
    ) {
        self.isSignedIn = isSignedIn
        self.accountLabel = accountLabel
        self.statusMessage = statusMessage
    }
}

public struct VoiceNoteState: Equatable, Sendable {
    public var isRecording: Bool
    public var isPlaying: Bool
    public var hasRecording: Bool
    public var durationSeconds: Int
    public var statusMessage: String

    public init(
        isRecording: Bool = false,
        isPlaying: Bool = false,
        hasRecording: Bool = false,
        durationSeconds: Int = 0,
        statusMessage: String = "Tap record to capture a quick memo"
    ) {
        self.isRecording = isRecording
        self.isPlaying = isPlaying
        self.hasRecording = hasRecording
        self.durationSeconds = durationSeconds
        self.statusMessage = statusMessage
    }
}

/// Shared App Group container resolver so signed Apple Watch & WidgetKit builds
/// share `group.com.pulseflow.shared`, while unsigned CI builds fall back cleanly
/// to `UserDefaults.standard`.
public enum PulseAppGroup {
    public static let identifier = "group.com.pulseflow.shared"

    public static var defaults: UserDefaults {
        if let shared = UserDefaults(suiteName: identifier) {
            return shared
        }
        return .standard
    }
}
