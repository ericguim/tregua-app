import SwiftData
import SwiftUI

class ShortcutTimerBlockingStrategy: BlockingStrategy {
  static var id: String = "ShortcutTimerBlockingStrategy"

  var name: String = "Tempo + manual"
  var description: String =
    "Escolha quanto dura o bloqueio. Para parar antes, use o botão Encerrar."
  var color: Color = .mint
  var pickerCategory: BlockingStrategyPickerCategory = .timers

  var hasTimer: Bool = true
  var startsManually: Bool = true

  var onSessionCreation: ((SessionStatus) -> Void)?
  var onErrorMessage: ((String) -> Void)?

  private let appBlocker: AppBlockerUtil = AppBlockerUtil()

  func getIdentifier() -> String {
    return ShortcutTimerBlockingStrategy.id
  }

  func startBlocking(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool?
  ) -> (any View)? {
    if forceStart == true || !profile.shouldAskForStartSettings {
      return startTimerSession(
        context: context,
        profile: profile,
        forceStart: forceStart ?? false
      )
    }

    return TimerDurationView(
      profileName: profile.name,
      initialConfiguration: StrategyTimerData.decode(profile.strategyData),
      onDurationSelected: { duration in
        if let strategyTimerData = StrategyTimerData.toData(from: duration) {
          profile.strategyData = strategyTimerData
          profile.updatedAt = Date()
          BlockedProfiles.updateSnapshot(for: profile)
          try? context.save()
        }

        _ = self.startTimerSession(context: context, profile: profile, forceStart: false)
      }
    )
  }

  private func startTimerSession(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool
  ) -> (any View)? {
    guard profile.strategyData != nil else {
      self.onErrorMessage?("Este perfil não tem uma duração definida")
      return nil
    }

    let activeSession = BlockedProfileSession.createSession(
      in: context,
      withTag: profile.blockingStrategyId ?? "ManualBlockingStrategy",
      withProfile: profile,
      forceStart: forceStart
    )

    DeviceActivityCenterUtil.startStrategyTimerActivity(for: profile)

    self.onSessionCreation?(.started(activeSession))

    return nil
  }

  func stopBlocking(
    context: ModelContext,
    session: BlockedProfileSession
  ) -> (any View)? {
    session.endSession()
    try? context.save()
    self.appBlocker.deactivateRestrictions()

    self.onSessionCreation?(.ended(session.blockedProfile))

    return nil
  }
}
