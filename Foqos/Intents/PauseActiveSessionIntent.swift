import AppIntents
import SwiftData

struct PauseActiveSessionIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  @MainActor
  private var modelContext: ModelContext {
    return modelContainer.mainContext
  }

  static var title: LocalizedStringResource = "Pausar sessão ativa do Trégua"
  static var description = IntentDescription(
    "Pausa a sessão ativa do Trégua quando o modo de bloqueio permite."
  )

  static var openAppWhenRun: Bool = false

  @MainActor
  func perform() async throws -> some IntentResult & ProvidesDialog {
    let profileName = try StrategyManager.shared.pauseActiveSessionFromBackground(
      context: modelContext
    )

    return .result(dialog: "Perfil pausado: \(profileName)")
  }
}
