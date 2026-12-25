import AppIntents
import SwiftData

struct EndBreakIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  static var title: LocalizedStringResource = "Encerrar intervalo do Trégua"
  static var description = IntentDescription(
    "Encerra o intervalo atual do Trégua e retoma o bloqueio. O tempo não usado continua disponível quando vários intervalos são permitidos. Não faz nada se não houver intervalo ativo."
  )
  static var openAppWhenRun: Bool = false

  @MainActor
  func perform() async throws -> some IntentResult & ProvidesDialog {
    guard
      let profileName = try StrategyManager.shared.endBreakFromBackground(
        context: modelContainer.mainContext
      )
    else {
      return .result(dialog: "Não há intervalo do Trégua ativo.")
    }

    return .result(dialog: "Intervalo encerrado. \(profileName) voltou a bloquear.")
  }
}
