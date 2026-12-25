import SwiftData
import SwiftUI

class NFCPauseTimerBlockingStrategy: BlockingStrategy {
  static var id: String = "NFCPauseTimerBlockingStrategy"

  var name: String = "Bloco + pausa com tempo"
  var description: String =
    "Escolha quanto dura a pausa. Encoste no bloco uma vez para pausar e de novo, durante a pausa, para parar de vez."
  var color: Color = .orange
  var pickerCategory: BlockingStrategyPickerCategory = .forever

  var usesNFC: Bool = true
  var hasPauseMode: Bool = true

  var onSessionCreation: ((SessionStatus) -> Void)?
  var onErrorMessage: ((String) -> Void)?

  private let nfcScanner: NFCScannerUtil = NFCScannerUtil()
  private let appBlocker: AppBlockerUtil = AppBlockerUtil()

  func getIdentifier() -> String {
    return NFCPauseTimerBlockingStrategy.id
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

    nfcScanner.onTagScanned = { tag in
      let tagId = tag.url ?? tag.id

      // Check strict mode - if physical unblock is set, it must match
      if session.blockedProfile.hasPhysicalUnblockItem(ofType: .nfc)
        && !session.blockedProfile.canUnblock(withCode: tagId, type: .nfc)
      {
        self.onErrorMessage?(
          "Este bloco não pode desbloquear este perfil. O perfil só aceita os blocos escolhidos em Desbloqueios físicos."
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
    }

    if isPauseActive {
      nfcScanner.scan(profileName: session.blockedProfile.name)
    } else {
      nfcScanner.scan(profileName: "\(session.blockedProfile.name) - Pausa")
    }

    return nil
  }
}
