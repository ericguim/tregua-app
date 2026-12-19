#if DEBUG
  import CoreNFC
  import Foundation

  /// Writes one Trégua tag: reads the UID, asks tregua-api to sign it, writes
  /// the signed URI, reads it back to check it and, if asked, locks the tag.
  final class TreguaTagWriter: NSObject, ObservableObject {
    struct Written: Identifiable {
      let id = UUID()
      let uid: String
      let payload: String
      let locked: Bool
      /// The tag already held this exact payload and was locked.
      let alreadyLocked: Bool
    }

    enum WriteError: LocalizedError {
      case unsupportedTag
      case tooSmall(Int, Int)
      case lockedWithOtherContent
      case verificationFailed
      case nfc(String)

      var errorDescription: String? {
        switch self {
        case .unsupportedTag: return "Use uma tag NTAG213 (ou outra NTAG/MIFARE Ultralight)."
        case .tooSmall(let need, let have):
          return "A tag é pequena demais (\(need) bytes, cabem \(have))."
        case .lockedWithOtherContent: return "Esta tag está travada com outro conteúdo."
        case .verificationFailed: return "A gravação não confere ao ler de volta."
        case .nfc(let message): return message
        }
      }
    }

    @Published private(set) var isWriting = false

    private var session: NFCTagReaderSession?
    private var api: TreguaAdminAPI?
    private var batchID: Int64 = 0
    private var lock = false
    private var publicKey = ""
    private var completion: ((Result<Written, Error>) -> Void)?

    /// Starts an NFC session for one tag. `publicKey` is the API's key, used to
    /// check what was written.
    func write(
      api: TreguaAdminAPI, batchID: Int64, publicKey: String, lock: Bool,
      completion: @escaping (Result<Written, Error>) -> Void
    ) {
      guard NFCTagReaderSession.readingAvailable else {
        completion(.failure(WriteError.nfc("NFC não disponível neste aparelho.")))
        return
      }
      self.api = api
      self.batchID = batchID
      self.publicKey = publicKey
      self.lock = lock
      self.completion = completion
      isWriting = true

      session = NFCTagReaderSession(pollingOption: [.iso14443], delegate: self, queue: nil)
      session?.alertMessage =
        lock
        ? "Aproxime a tag. Ela será gravada e TRAVADA para sempre."
        : "Aproxime a tag para gravar (sem travar)."
      session?.begin()
    }

    private func finish(_ result: Result<Written, Error>) {
      DispatchQueue.main.async {
        guard let completion = self.completion else { return }
        self.completion = nil
        self.isWriting = false
        completion(result)
      }
    }

    private func fail(_ session: NFCTagReaderSession, _ error: Error) {
      session.invalidate(errorMessage: error.localizedDescription)
      finish(.failure(error))
    }

    private func handle(_ tag: NFCMiFareTag, session: NFCTagReaderSession) {
      let uid = tag.identifier.hexEncodedString()
      guard let api else { return }
      session.alertMessage = "Assinando a tag \(uid)…"

      Task {
        do {
          let signed = try await api.signTag(batchID: batchID, uid: uid)
          self.write(signed, to: tag, session: session)
        } catch {
          self.fail(session, error)
        }
      }
    }

    private func write(
      _ signed: TreguaAdminAPI.SignedTag, to tag: NFCMiFareTag, session: NFCTagReaderSession
    ) {
      tag.queryNDEFStatus { status, capacity, error in
        if let error {
          return self.fail(session, WriteError.nfc(error.localizedDescription))
        }
        switch status {
        case .readOnly:
          // Already written and locked: fine if it holds this payload.
          self.readBack(tag, session: session, expected: signed) { ok in
            if ok {
              self.succeed(session, signed, locked: true, alreadyLocked: true)
            } else {
              self.fail(session, WriteError.lockedWithOtherContent)
            }
          }
        case .readWrite:
          guard let url = URL(string: signed.payload),
            let record = NFCNDEFPayload.wellKnownTypeURIPayload(url: url)
          else { return self.fail(session, WriteError.verificationFailed) }
          let message = NFCNDEFMessage(records: [record])
          guard message.length <= capacity else {
            return self.fail(session, WriteError.tooSmall(message.length, capacity))
          }
          session.alertMessage = "Gravando…"
          tag.writeNDEF(message) { error in
            if let error {
              return self.fail(session, WriteError.nfc("Falha ao gravar: \(error.localizedDescription)"))
            }
            self.readBack(tag, session: session, expected: signed) { ok in
              guard ok else { return self.fail(session, WriteError.verificationFailed) }
              guard self.lock else {
                return self.succeed(session, signed, locked: false, alreadyLocked: false)
              }
              session.alertMessage = "Travando…"
              tag.writeLock { error in
                if let error {
                  return self.fail(
                    session, WriteError.nfc("Gravada, mas não travou: \(error.localizedDescription)"))
                }
                self.succeed(session, signed, locked: true, alreadyLocked: false)
              }
            }
          }
        default:
          self.fail(session, WriteError.unsupportedTag)
        }
      }
    }

    /// Reads the tag back and checks it holds the expected, valid signature.
    private func readBack(
      _ tag: NFCMiFareTag, session: NFCTagReaderSession, expected: TreguaAdminAPI.SignedTag,
      completion: @escaping (Bool) -> Void
    ) {
      tag.readNDEF { message, _ in
        let payloads = message?.records.compactMap { $0.wellKnownTypeURIPayload()?.absoluteString } ?? []
        let ok =
          payloads == [expected.payload]
          && TreguaTag.verify(
            uid: expected.uid, payload: expected.payload, publicKeyBase64: self.publicKey) == nil
        completion(ok)
      }
    }

    private func succeed(
      _ session: NFCTagReaderSession, _ signed: TreguaAdminAPI.SignedTag, locked: Bool,
      alreadyLocked: Bool
    ) {
      session.alertMessage = locked ? "✓ Tag gravada e travada" : "✓ Tag gravada"
      session.invalidate()
      finish(
        .success(
          Written(uid: signed.uid, payload: signed.payload, locked: locked, alreadyLocked: alreadyLocked)
        ))
    }
  }

  extension TreguaTagWriter: NFCTagReaderSessionDelegate {
    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
      // Called after every session ends; only reports it if nothing else did.
      let code = (error as? NFCReaderError)?.code
      if code == .readerSessionInvalidationErrorUserCanceled {
        finish(.failure(WriteError.nfc("Cancelado.")))
      } else {
        finish(.failure(WriteError.nfc(error.localizedDescription)))
      }
      self.session = nil
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
      guard tags.count == 1, let first = tags.first else {
        session.alertMessage = "Aproxime uma tag por vez."
        session.restartPolling()
        return
      }
      guard case .miFare(let tag) = first else {
        return fail(session, WriteError.unsupportedTag)
      }
      session.connect(to: first) { error in
        if let error {
          return self.fail(session, WriteError.nfc("Erro de conexão: \(error.localizedDescription)"))
        }
        self.handle(tag, session: session)
      }
    }
  }
#endif
