import AppIntents
import SwiftData

struct StopActiveSessionIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  @MainActor
  private var modelContext: ModelContext {
    return modelContainer.mainContext
  }

  static var title: LocalizedStringResource = "Encerrar sessão ativa do Trégua"
  static var description = IntentDescription(
    "Tenta encerrar a sessão ativa do Trégua."
  )

  static var openAppWhenRun: Bool = false

  @MainActor
  func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
    let strategyManager = StrategyManager.shared

    // Load the active session
    strategyManager.loadActiveSession(context: modelContext)

    // Check if there's an active session
    guard let blockedProfile = strategyManager.activeSession?.blockedProfile,
      strategyManager.isBlocking
    else {
      return .result(value: true, dialog: "Não há sessão do Trégua para encerrar")
    }

    let profileName = blockedProfile.name

    // Check if the profile has background stops disabled
    if blockedProfile.disableBackgroundStops {
      return .result(value: false, dialog: "Este perfil só pode ser encerrado dentro do Trégua: \(profileName)")
    }

    // Stop the session using the manual strategy
    strategyManager.stopSessionFromBackground(
      blockedProfile.id,
      context: modelContext
    )

    if let errorMessage = strategyManager.errorMessage {
      return .result(value: false, dialog: "\(errorMessage)")
    }

    return .result(value: true, dialog: "Perfil encerrado: \(profileName)")
  }
}
