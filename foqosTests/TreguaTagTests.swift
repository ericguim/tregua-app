import XCTest

@testable import foqos

final class TreguaTagTests: XCTestCase {
  // Fixed vector shared with tregua-api (internal/tagsig TestVector), signed with
  // a test-only key whose seed is the bytes 1...32.
  let testPublicKey = "ebVWLo/mVPlAeLES6KmLp5AfhTrmlb7X4OORC60ElmQ="
  let uid = "04A1B2C3D4E5F6"
  let payload =
    "https://tregua.social/t/v1/ePmpExMfLWCIMXRZwBGwZ7I95N2zvcJAK4PQ5JRxfBSOn0fHbRGAoqXQWdoFSs7wkT838VAVqt2NpK81RBLJAQ"

  func testAcceptsSignedTag() {
    XCTAssertNil(TreguaTag.verify(uid: uid, payload: payload, publicKeyBase64: testPublicKey))
    XCTAssertNil(
      TreguaTag.verify(
        uid: "04:a1:b2:c3:d4:e5:f6", payload: payload, publicKeyBase64: testPublicKey))
  }

  func testRejectsPayloadCopiedToAnotherTag() {
    XCTAssertEqual(
      TreguaTag.verify(uid: "04A1B2C3D4E5F7", payload: payload, publicKeyBase64: testPublicKey),
      .invalidSignature)
  }

  func testRejectsTagsWithoutTreguaPayload() {
    XCTAssertEqual(
      TreguaTag.verify(uid: uid, payload: nil, publicKeyBase64: testPublicKey), .notTreguaTag)
    XCTAssertEqual(
      TreguaTag.verify(
        uid: uid, payload: "https://tregua.social/profile/abc", publicKeyBase64: testPublicKey),
      .notTreguaTag)
    XCTAssertEqual(
      TreguaTag.verify(
        uid: uid, payload: TreguaTag.prefix + "not-a-signature", publicKeyBase64: testPublicKey),
      .notTreguaTag)
  }

  func testRejectsOtherKey() {
    let otherKey = "/NlwyvoRW3RjYmGPsck+YKvrD9HGdghl/LPt1l3x1H4="
    XCTAssertEqual(
      TreguaTag.verify(uid: uid, payload: payload, publicKeyBase64: otherKey), .invalidSignature)
  }

  func testRejectsEverythingWithoutPublicKey() {
    XCTAssertEqual(
      TreguaTag.verify(uid: uid, payload: payload, publicKeyBase64: "not-configured"),
      .missingPublicKey)
  }

  func testNormalizeUID() {
    XCTAssertEqual(TreguaTag.normalizeUID("04:a1:b2:c3"), "04A1B2C3")
    XCTAssertNil(TreguaTag.normalizeUID("zz"))
    XCTAssertNil(TreguaTag.normalizeUID("0102"))
  }

  #if DEBUG
    func testDebugOverrideKeyIsUsedByDefault() {
      let saved = TreguaDevConfig.publicKeyOverride
      defer { TreguaDevConfig.publicKeyOverride = saved }

      TreguaDevConfig.publicKeyOverride = testPublicKey
      XCTAssertTrue(TreguaTag.isConfigured)
      XCTAssertFalse(TreguaTag.acceptsUnsignedTags)
      XCTAssertNil(TreguaTag.verify(uid: uid, payload: payload))
      XCTAssertEqual(TreguaTag.verify(uid: uid, payload: nil), .notTreguaTag)

      TreguaDevConfig.publicKeyOverride = nil
      XCTAssertEqual(TreguaTag.publicKeyBase64, TreguaTag.productionPublicKeyBase64)
    }

    func testDevAPIBaseURLIsTrimmed() {
      let saved = TreguaDevConfig.apiBaseURL
      defer { TreguaDevConfig.apiBaseURL = saved }

      TreguaDevConfig.apiBaseURL = " http://mac.local:8080/ "
      XCTAssertEqual(TreguaDevConfig.apiBaseURL, "http://mac.local:8080")
      XCTAssertEqual(
        TreguaActivationReporter.endpoint.absoluteString, "http://mac.local:8080/v1/activations")
    }
  #endif
}
