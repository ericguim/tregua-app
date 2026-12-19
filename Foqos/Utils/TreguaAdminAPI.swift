#if DEBUG
  import Foundation

  /// Client for the tregua-api admin routes used by the tag writing mode.
  struct TreguaAdminAPI {
    struct Batch: Decodable, Identifiable, Hashable {
      let id: Int64
      let name: String
      let notes: String
      let created_at: String
    }

    struct SignedTag: Decodable {
      let uid: String
      let payload: String
    }

    struct APIError: LocalizedError {
      let status: Int
      let code: String
      var errorDescription: String? {
        switch code {
        case "unauthorized": return "Token de admin inválido."
        case "batch_exists": return "Já existe um lote com esse nome."
        case "batch_not_found": return "Lote não encontrado."
        case "tag_in_other_batch": return "Esta tag já foi gravada em outro lote."
        case "invalid_uid": return "UID da tag inválido."
        default: return "Erro da API (\(status)): \(code)"
        }
      }
    }

    let baseURL: String
    let token: String
    var session: URLSession = .shared

    func publicKey() async throws -> String {
      struct Response: Decodable { let public_key: String }
      let r: Response = try await request("GET", "/v1/public-key")
      return r.public_key
    }

    func batches() async throws -> [Batch] {
      struct Response: Decodable { let batches: [Batch] }
      let r: Response = try await request("GET", "/v1/admin/batches")
      return r.batches
    }

    func createBatch(name: String, notes: String = "") async throws -> Batch {
      try await request("POST", "/v1/admin/batches", body: ["name": name, "notes": notes])
    }

    func signTag(batchID: Int64, uid: String) async throws -> SignedTag {
      try await request(
        "POST", "/v1/admin/tags", body: ["batch_id": batchID, "uid": uid] as [String: Any])
    }

    private func request<T: Decodable>(
      _ method: String, _ path: String, body: [String: Any]? = nil
    ) async throws -> T {
      guard let url = URL(string: baseURL + path) else {
        throw URLError(.badURL)
      }
      var req = URLRequest(url: url, timeoutInterval: 15)
      req.httpMethod = method
      req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
      if let body {
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
      }
      let (data, response) = try await session.data(for: req)
      let status = (response as? HTTPURLResponse)?.statusCode ?? 0
      guard (200..<300).contains(status) else {
        let code =
          (try? JSONDecoder().decode([String: String].self, from: data))?["error"] ?? "http_\(status)"
        throw APIError(status: status, code: code)
      }
      return try JSONDecoder().decode(T.self, from: data)
    }
  }
#endif
