import AppIntents
import SwiftData

struct GetActiveSessionInfoIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  @MainActor
  private var modelContext: ModelContext {
    return modelContainer.mainContext
  }

  static var title: LocalizedStringResource = "Obter informações da sessão ativa"
  static var description = IntentDescription(
    "Obtém o nome do perfil, o início e, se houver, o término da sessão ativa do Trégua."
  )

  static var openAppWhenRun: Bool = false

  @MainActor
  func perform() async throws
    -> some IntentResult & ReturnsValue<ActiveSessionInfoEntity?> & ProvidesDialog
  {
    let strategyManager = StrategyManager.shared
    strategyManager.loadActiveSession(context: modelContext)

    guard let activeSession = strategyManager.activeSession, activeSession.isActive else {
      return .result(
        value: Optional<ActiveSessionInfoEntity>.none,
        dialog: "Não há sessão do Trégua ativa."
      )
    }

    let sessionInfo = ActiveSessionInfoEntity(session: activeSession)
    return .result(
      value: Optional(sessionInfo),
      dialog: "\(activeSession.blockedProfile.name) está ativo."
    )
  }
}
