import CryptoKit
import Foundation

/// Checks that an NFC tag is a genuine Trégua block.
///
/// A Trégua tag carries one NDEF URI record:
///
///     https://tregua.social/t/v1/<signature>
///
/// `<signature>` is the base64url (no padding) Ed25519 signature of
/// `tregua:v1:<UID>`, with `<UID>` the tag's serial number in uppercase hex
/// (as `Data.hexEncodedString()` gives it). Tags are signed by tregua-api with
/// a private key that never leaves the server; the app only holds the public
/// key, so the check works offline and the app cannot be used to forge tags.
/// Copying a tag's content onto another tag fails, because the UID changes.
enum TreguaTag {
  static let prefix = "https://tregua.social/t/v1/"

  /// Public key of the tag signing key, from tregua-api `GET /v1/public-key`.
  /// TODO: replace with the production key before the first TestFlight build.
  static let productionPublicKeyBase64 = "REPLACE_WITH_PRODUCTION_PUBLIC_KEY"

  /// The key tags are checked against. Debug builds use the key of the API the
  /// writing mode is connected to, when there is one.
  static var publicKeyBase64: String {
    #if DEBUG
      if let key = TreguaDevConfig.publicKeyOverride { return key }
    #endif
    return productionPublicKeyBase64
  }

  static var isConfigured: Bool { publicKey(from: publicKeyBase64) != nil }

  /// Until the production key is set, debug builds accept any tag so the app
  /// can be tried with plain tags. Release builds never accept unsigned tags.
  static var acceptsUnsignedTags: Bool {
    #if DEBUG
      return !isConfigured
    #else
      return false
    #endif
  }

  enum Failure: Error, Equatable {
    case invalidUID
    case notTreguaTag
    case invalidSignature
    case missingPublicKey
  }

  static func normalizeUID(_ uid: String) -> String? {
    let hex = uid.uppercased().filter { $0 != ":" && $0 != "-" && $0 != " " }
    guard hex.count % 2 == 0, (8...20).contains(hex.count),
      hex.allSatisfy({ $0.isHexDigit })
    else { return nil }
    return hex
  }

  /// Returns nil if the payload is a valid Trégua signature for this UID.
  static func verify(
    uid: String, payload: String?, publicKeyBase64: String = publicKeyBase64
  ) -> Failure? {
    guard let key = publicKey(from: publicKeyBase64) else { return .missingPublicKey }
    guard let normalized = normalizeUID(uid) else { return .invalidUID }
    guard let payload, payload.hasPrefix(prefix),
      let signature = base64URLDecode(String(payload.dropFirst(prefix.count))),
      signature.count == 64
    else { return .notTreguaTag }

    let message = Data("tregua:v1:\(normalized)".utf8)
    return key.isValidSignature(signature, for: message) ? nil : .invalidSignature
  }

  private static func publicKey(from base64: String) -> Curve25519.Signing.PublicKey? {
    guard let raw = Data(base64Encoded: base64) else { return nil }
    return try? Curve25519.Signing.PublicKey(rawRepresentation: raw)
  }

  static func base64URLDecode(_ string: String) -> Data? {
    var s = string.replacingOccurrences(of: "-", with: "+")
      .replacingOccurrences(of: "_", with: "/")
    if s.contains("=") { return nil }
    s += String(repeating: "=", count: (4 - s.count % 4) % 4)
    return Data(base64Encoded: s)
  }
}
