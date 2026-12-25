import AppIntents
import SwiftData

struct StartBreakIntent: AppIntent {
  @Dependency(key: "ModelContainer")
  private var modelContainer: ModelContainer

  static var title: LocalizedStringResource = "Iniciar intervalo do Trégua"
  static var description = IntentDescription(
    "Inicia um intervalo na sessão ativa do Trégua, usando o tempo que resta. O perfil precisa permitir intervalos."
  )
  static var openAppWhenRun: Bool = false

  @MainActor
  func perform() async throws -> some IntentResult & ProvidesDialog {
    let result = try StrategyManager.shared.startBreakFromBackground(
      context: modelContainer.mainContext
    )

    if result.didChange {
      return .result(dialog: "Intervalo de \(result.profileName) iniciado.")
    }
    return .result(dialog: "\(result.profileName) já está em intervalo.")
  }
}
