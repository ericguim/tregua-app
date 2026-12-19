import Foundation

/// Tells tregua-api that a Trégua tag was used, for sales and copy statistics.
///
/// Fire-and-forget: blocking and unblocking never wait for it, and a failed
/// report (offline, server down) is simply dropped. The device is identified
/// only by a random ID created on first use; no account or personal data.
final class TreguaActivationReporter {
  static let shared = TreguaActivationReporter()

  static var endpoint: URL {
    #if DEBUG
      if let url = URL(string: TreguaDevConfig.apiBaseURL + "/v1/activations") { return url }
    #endif
    return URL(string: "https://api.tregua.social/v1/activations")!
  }
  private static let deviceIdKey = "tregua.activation.deviceId"

  private let session: URLSession
  private let defaults: UserDefaults

  init(session: URLSession = .shared, defaults: UserDefaults = .standard) {
    self.session = session
    self.defaults = defaults
  }

  var deviceId: String {
    if let id = defaults.string(forKey: Self.deviceIdKey) { return id }
    let id = UUID().uuidString
    defaults.set(id, forKey: Self.deviceIdKey)
    return id
  }

  func report(uid: String, payload: String) {
    let body: [String: String] = [
      "uid": uid,
      "payload": payload,
      "device_id": deviceId,
      "app_version": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString")
        as? String ?? "",
    ]
    var request = URLRequest(url: Self.endpoint, timeoutInterval: 10)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try? JSONSerialization.data(withJSONObject: body)

    session.dataTask(with: request) { _, response, error in
      if let error {
        print("Trégua activation report failed: \(error.localizedDescription)")
      } else if let http = response as? HTTPURLResponse, http.statusCode != 200 {
        print("Trégua activation report rejected: HTTP \(http.statusCode)")
      }
    }.resume()
  }
}
