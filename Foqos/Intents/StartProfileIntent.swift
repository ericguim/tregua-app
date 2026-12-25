import AppIntents
import SwiftData

struct StartProfileIntent: LiveActivityIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  @MainActor
  private var modelContext: ModelContext {
    return modelContainer.mainContext
  }

  @Parameter(title: "Perfil") var profile: BlockedProfileEntity

  @Parameter(title: "Duração em minutos (opcional)") var durationInMinutes: Int?

  static var title: LocalizedStringResource = "Iniciar perfil do Trégua"

  static var parameterSummary: some ParameterSummary {
    Summary("Iniciar \(\.$profile)") {
      \.$durationInMinutes
    }
  }

  static var description = IntentDescription(
    "Inicia um perfil de bloqueio do Trégua. Se quiser, informe a duração em minutos (15 a 1440)."
  )

  @MainActor
  func perform() async throws -> some IntentResult {
    StrategyManager.shared.startSessionFromBackground(
      profile.id,
      context: modelContext,
      durationInMinutes: durationInMinutes
    )

    return .result()
  }
}
