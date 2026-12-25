import CodeScanner
import SwiftData
import SwiftUI

class QRManualBlockingStrategy: BlockingStrategy {
  static var id: String = "QRManualBlockingStrategy"

  var name: String = "Manual + QR code"
  var description: String =
    "Comece pelo app. Para parar, escaneie qualquer QR code ou código de barras. Use Desbloqueios físicos para aceitar só os códigos que você escolher."
  var color: Color = .pink
  var pickerCategory: BlockingStrategyPickerCategory = .easyToStart

  var usesQRCode: Bool = true
  var startsManually: Bool = true

  var onSessionCreation: ((SessionStatus) -> Void)?
  var onErrorMessage: ((String) -> Void)?

  private let appBlocker: AppBlockerUtil = AppBlockerUtil()

  func getIdentifier() -> String {
    return QRManualBlockingStrategy.id
  }

  func startBlocking(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool?
  ) -> (any View)? {
    self.appBlocker.activateRestrictions(for: BlockedProfiles.getSnapshot(for: profile))

    let activeSession =
      BlockedProfileSession
      .createSession(
        in: context,
        withTag: ManualBlockingStrategy.id,
        withProfile: profile,
        forceStart: forceStart ?? false
      )

    self.onSessionCreation?(.started(activeSession))

    return nil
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

        if session.blockedProfile.hasPhysicalUnblockItem(ofType: .qrCode)
          && !session.blockedProfile.canUnblock(withCode: tag, type: .qrCode)
        {
          self.onErrorMessage?(
            "Este QR code não pode desbloquear este perfil. O perfil só aceita os códigos escolhidos em Desbloqueios físicos."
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
