#if DEBUG
  import Foundation
  import Security

  /// Settings for the tag writing mode. Debug builds only: the App Store build
  /// has no writing mode, no admin token and always uses the production key.
  enum TreguaDevConfig {
    static let defaultAPIBaseURL = "https://api.tregua.social"

    private static let baseURLKey = "tregua.dev.apiBaseURL"
    private static let publicKeyKey = "tregua.dev.publicKey"
    private static let tokenAccount = "tregua.dev.adminToken"

    /// Base URL of tregua-api, e.g. http://MacBook.local:8080 for a local API.
    static var apiBaseURL: String {
      get { UserDefaults.standard.string(forKey: baseURLKey) ?? defaultAPIBaseURL }
      set {
        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
          .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        UserDefaults.standard.set(trimmed.isEmpty ? nil : trimmed, forKey: baseURLKey)
      }
    }

    /// Public key fetched from the API in the writing mode. While set, it
    /// replaces TreguaTag's production key, so tags signed by a test API work.
    static var publicKeyOverride: String? {
      get { UserDefaults.standard.string(forKey: publicKeyKey) }
      set { UserDefaults.standard.set(newValue, forKey: publicKeyKey) }
    }

    /// ADMIN_TOKEN of the API, kept in the Keychain.
    static var adminToken: String? {
      get {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
          let data = item as? Data
        else { return nil }
        return String(data: data, encoding: .utf8)
      }
      set {
        SecItemDelete(baseQuery as CFDictionary)
        guard let newValue, !newValue.isEmpty else { return }
        var query = baseQuery
        query[kSecValueData as String] = Data(newValue.utf8)
        query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        SecItemAdd(query as CFDictionary, nil)
      }
    }

    private static var baseQuery: [String: Any] {
      [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "social.tregua.app.dev",
        kSecAttrAccount as String: tokenAccount,
      ]
    }
  }
#endif
