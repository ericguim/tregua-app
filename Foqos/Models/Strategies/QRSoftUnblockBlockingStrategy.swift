import SwiftData
import SwiftUI

final class QRSoftUnblockBlockingStrategy: BlockingStrategy {
  static var id: String = SoftUnblockSessionLifecycleHandler.qrStrategyId

  var name: String = "Acesso temporário + QR code"
  var description: String =
    "Bloqueia os apps, mas permite algumas aberturas rápidas quando você precisar. Escaneie um QR code ou código de barras para encerrar a sessão."
  var color: Color = .purple
  var pickerCategory: BlockingStrategyPickerCategory = .forever

  var usesQRCode: Bool = true
  var startsManually: Bool = true
  var allowsTimedBreaks: Bool = false
  var supportsAllowMode: Bool = false
  var startViewPresentationDetents: Set<PresentationDetent> = [.large]

  var onSessionCreation: ((SessionStatus) -> Void)?
  var onErrorMessage: ((String) -> Void)?

  private let appBlocker = AppBlockerUtil()

  func getIdentifier() -> String {
    Self.id
  }

  func startBlocking(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool?
  ) -> (any View)? {
    if !profile.shouldAskForStartSettings {
      startSession(
        context: context,
        profile: profile,
        forceStart: forceStart ?? false
      )
      return nil
    }

    return SoftUnblockConfigurationView(
      profileName: profile.name,
      initialConfiguration: SoftUnblockStrategyData.decode(profile.strategyData),
      onStart: { configuration in
        guard let data = SoftUnblockStrategyData.encode(configuration) else {
          self.onErrorMessage?("Não foi possível salvar os ajustes de acesso temporário.")
          return
        }

        profile.strategyData = data
        profile.updatedAt = Date()

        do {
          try context.save()
        } catch {
          self.onErrorMessage?("Não foi possível salvar os ajustes de acesso temporário.")
          return
        }

        BlockedProfiles.updateSnapshot(for: profile)

        self.startSession(
          context: context,
          profile: profile,
          forceStart: forceStart ?? false
        )
      }
    )
  }

  private func startSession(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool
  ) {
    let activeSession = BlockedProfileSession.createSession(
      in: context,
      withTag: Self.id,
      withProfile: profile,
      forceStart: forceStart
    )

    appBlocker.activateRestrictions(for: BlockedProfiles.getSnapshot(for: profile))
    onSessionCreation?(.started(activeSession))
  }

  func stopBlocking(
    context: ModelContext,
    session: BlockedProfileSession
  ) -> (any View)? {
    LabeledCodeScannerView(
      heading: "Escaneie para encerrar",
      subtitle: "Aponte a câmera para um QR code ou código de barras para encerrar o perfil."
    ) { result in
      switch result {
      case .success(let result):
        let code = result.string

        if session.blockedProfile.hasPhysicalUnblockItem(ofType: .qrCode)
          && !session.blockedProfile.canUnblock(withCode: code, type: .qrCode)
        {
          self.onErrorMessage?(
            "Este código não encerra este perfil."
          )
          return
        }

        self.endSession(context: context, session: session)
      case .failure(let error):
        self.onErrorMessage?(error.localizedDescription)
      }
    }
  }

  private func endSession(context: ModelContext, session: BlockedProfileSession) {
    session.endSession()

    do {
      try context.save()
    } catch {
      onErrorMessage?("Não foi possível salvar a sessão concluída.")
    }

    appBlocker.deactivateRestrictions()
    onSessionCreation?(.ended(session.blockedProfile))
  }
}
