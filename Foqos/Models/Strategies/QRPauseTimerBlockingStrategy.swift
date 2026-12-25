import CodeScanner
import SwiftData
import SwiftUI

class QRPauseTimerBlockingStrategy: BlockingStrategy {
  static var id: String = "QRPauseTimerBlockingStrategy"

  var name: String = "QR code + pausa com tempo"
  var description: String =
    "Escolha quanto dura a pausa. Escaneie um QR code ou código de barras uma vez para pausar e de novo, durante a pausa, para parar de vez."
  var color: Color = .indigo
  var pickerCategory: BlockingStrategyPickerCategory = .forever

  var usesQRCode: Bool = true
  var hasPauseMode: Bool = true

  var onSessionCreation: ((SessionStatus) -> Void)?
  var onErrorMessage: ((String) -> Void)?

  private let appBlocker: AppBlockerUtil = AppBlockerUtil()

  func getIdentifier() -> String {
    return QRPauseTimerBlockingStrategy.id
  }

  func startBlocking(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool?
  ) -> (any View)? {
    if !profile.shouldAskForStartSettings {
      startPauseTimerSession(
        context: context,
        profile: profile,
        forceStart: forceStart ?? false
      )
      return nil
    }

    let pauseTimerData = StrategyPauseTimerData.toStrategyPauseTimerData(
      from: profile.strategyData
    )

    return PauseDurationView(
      profileName: profile.name,
      initialDurationMinutes: pauseTimerData.pauseDurationInMinutes,
      onDurationSelected: { pauseDurationMinutes in
        // Save the pause duration to the profile
        let pauseTimerData = StrategyPauseTimerData(
          pauseDurationInMinutes: pauseDurationMinutes)
        if let data = StrategyPauseTimerData.toData(from: pauseTimerData) {
          profile.strategyData = data
          profile.updatedAt = Date()
          BlockedProfiles.updateSnapshot(for: profile)
          try? context.save()
        }

        self.startPauseTimerSession(
          context: context,
          profile: profile,
          forceStart: forceStart ?? false
        )
      }
    )
  }

  private func startPauseTimerSession(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool
  ) {
    appBlocker.activateRestrictions(for: BlockedProfiles.getSnapshot(for: profile))

    let activeSession = BlockedProfileSession.createSession(
      in: context,
      withTag: Self.id,
      withProfile: profile,
      forceStart: forceStart
    )

    onSessionCreation?(.started(activeSession))
  }

  func stopBlocking(
    context: ModelContext,
    session: BlockedProfileSession
  ) -> (any View)? {
    let isPauseActive = session.isPauseActive
    let heading = isPauseActive ? "Escaneie para encerrar" : "Escaneie para pausar"
    let subtitle =
      isPauseActive
      ? "Aponte a câmera para um QR code para encerrar o perfil de vez."
      : "Aponte a câmera para um QR code para pausar o perfil por um tempo."

    return LabeledCodeScannerView(
      heading: heading,
      subtitle: subtitle
    ) { result in
      switch result {
      case .success(let result):
        let tag = result.string

        // Check strict mode - if physical unblock is set, it must match
        if session.blockedProfile.hasPhysicalUnblockItem(ofType: .qrCode)
          && !session.blockedProfile.canUnblock(withCode: tag, type: .qrCode)
        {
          self.onErrorMessage?(
            "Este QR code não pode desbloquear este perfil. O perfil só aceita os códigos escolhidos em Desbloqueios físicos."
          )
          return
        }

        if isPauseActive {
          // Pause is active - user wants to fully stop the session
          DeviceActivityCenterUtil.removePauseTimerActivity(for: session.blockedProfile)
          session.endSession()
          try? context.save()
          self.appBlocker.deactivateRestrictions()
          self.onSessionCreation?(.ended(session.blockedProfile))
        } else {
          // No pause active - initiate pause mode
          DeviceActivityCenterUtil.startPauseTimerActivity(for: session.blockedProfile)

          self.onSessionCreation?(.paused)
        }

      case .failure(let error):
        self.onErrorMessage?(error.localizedDescription)
      }
    }
  }
}
