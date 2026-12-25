import AppIntents
import SwiftData

struct StopProfileIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  @MainActor
  private var modelContext: ModelContext {
    return modelContainer.mainContext
  }

  @Parameter(title: "Perfil") var profile: BlockedProfileEntity

  static var title: LocalizedStringResource = "Encerrar perfil do Trégua"

  static var parameterSummary: some ParameterSummary {
    Summary("Encerrar \(\.$profile)")
  }

  static var description = IntentDescription(
    "Encerra um perfil de bloqueio do Trégua."
  )

  @MainActor
  func perform() async throws -> some IntentResult {
    let strategyManager = StrategyManager.shared

    strategyManager
      .stopSessionFromBackground(
        profile.id,
        context: modelContext
      )

    if let errorMessage = strategyManager.errorMessage {
      throw FoqosControlError.actionFailed(errorMessage)
    }

    return .result()
  }
}
