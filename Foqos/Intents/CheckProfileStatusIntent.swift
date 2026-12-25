import AppIntents
import SwiftData

struct CheckProfileStatusIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  @MainActor
  private var modelContext: ModelContext {
    return modelContainer.mainContext
  }

  @Parameter(title: "Perfil") var profile: BlockedProfileEntity

  static var title: LocalizedStringResource = "Status do perfil Trégua"
  static var parameterSummary: some ParameterSummary {
    Summary("Verificar se \(\.$profile) está ativo")
  }
  static var description = IntentDescription(
    "Verifica se um perfil do Trégua está ativo e devolve verdadeiro ou falso.")

  @MainActor
  func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
    let strategyManager = StrategyManager.shared

    // Load the active session (this syncs scheduled sessions)
    strategyManager.loadActiveSession(context: modelContext)

    // Check if there's an active session and if it belongs to the specified profile
    let isActive = strategyManager.activeSession?.blockedProfile.id == profile.id

    let dialogMessage =
      isActive
      ? "\(profile.name) está ativo."
      : "\(profile.name) não está ativo."

    return .result(
      value: isActive,
      dialog: .init(stringLiteral: dialogMessage)
    )
  }
}
