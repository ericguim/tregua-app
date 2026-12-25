import AppIntents
import SwiftData

struct CheckSessionActiveIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  @MainActor
  private var modelContext: ModelContext {
    return modelContainer.mainContext
  }

  static var title: LocalizedStringResource = "Verificar se há sessão do Trégua ativa"
  static var description = IntentDescription(
    "Verifica se há uma sessão de bloqueio do Trégua ativa e devolve verdadeiro ou falso. Útil em automações e atalhos."
  )

  static var openAppWhenRun: Bool = false

  @MainActor
  func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
    let strategyManager = StrategyManager.shared

    // Load the active session (this syncs scheduled sessions)
    strategyManager.loadActiveSession(context: modelContext)

    // Check if there's an active blocking session that is NOT on a break
    let isActive = strategyManager.isBlocking && !strategyManager.isBreakActive

    let dialogMessage =
      isActive
      ? "Há uma sessão do Trégua ativa."
      : "Não há sessão do Trégua ativa."

    return .result(
      value: isActive,
      dialog: .init(stringLiteral: dialogMessage)
    )
  }
}
