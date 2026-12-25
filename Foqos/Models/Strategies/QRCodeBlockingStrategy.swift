import CodeScanner
import SwiftData
import SwiftUI

class QRCodeBlockingStrategy: BlockingStrategy {
  static var id: String = "QRCodeBlockingStrategy"

  var name: String = "QR code ou código de barras"
  var description: String =
    "Escaneie um QR code ou código de barras para começar. Para parar, escaneie o mesmo código."
  var color: Color = .pink
  var pickerCategory: BlockingStrategyPickerCategory = .mostPopular

  var usesQRCode: Bool = true
  var requiresSameCodeToStop: Bool = true

  var onSessionCreation: ((SessionStatus) -> Void)?
  var onErrorMessage: ((String) -> Void)?

  private let appBlocker: AppBlockerUtil = AppBlockerUtil()

  func getIdentifier() -> String {
    return QRCodeBlockingStrategy.id
  }

  func startBlocking(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool?
  ) -> (any View)? {
    return LabeledCodeScannerView(
      heading: "Escaneie para iniciar",
      subtitle: "Aponte a câmera para um QR code para ativar o perfil."
    ) { result in
      switch result {
      case .success(let result):
        self.appBlocker.activateRestrictions(for: BlockedProfiles.getSnapshot(for: profile))

        let tag = result.string
        let activeSession =
          BlockedProfileSession
          .createSession(
            in: context,
            withTag: tag,
            withProfile: profile,
            forceStart: forceStart ?? false
          )
        self.onSessionCreation?(.started(activeSession))
      case .failure(let error):
        self.onErrorMessage?(error.localizedDescription)
      }
    }
  }

  func stopBlocking(
    context: ModelContext,
    session: BlockedProfileSession
  ) -> (any View)? {
    return LabeledCodeScannerView(
      heading: "Escaneie para encerrar",
      subtitle: "Aponte a câmera para um QR code para desativar o perfil."
    ) { result in
      switch result {
      case .success(let result):
        let tag = result.string

        // Validate the scanned QR code for unblocking
        if session.blockedProfile.hasPhysicalUnblockItem(ofType: .qrCode) {
          if !session.blockedProfile.canUnblock(withCode: tag, type: .qrCode) {
            self.onErrorMessage?(
              "Este QR code não pode desbloquear este perfil. O perfil só aceita os códigos escolhidos em Desbloqueios físicos."
            )
            return
          }
        } else if !session.forceStarted && session.tag != tag {
          // No physical unblock code - must use original session code (unless force started)
          self.onErrorMessage?(
            "Para parar, escaneie o mesmo código que iniciou a sessão."
          )
          return
        }

        session.endSession()
        try? context.save()
        self.appBlocker.deactivateRestrictions()

        self.onSessionCreation?(.ended(session.blockedProfile))
      case .failure(let error):
        self.onErrorMessage?(error.localizedDescription)
      }
    }
  }
}
