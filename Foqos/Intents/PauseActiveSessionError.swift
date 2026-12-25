import Foundation

enum PauseActiveSessionError: LocalizedError, Equatable {
  case noActiveSession
  case unsupportedStrategy(profileName: String)
  case alreadyPaused(profileName: String)
  case breakActive(profileName: String)
  case schedulingFailed(profileName: String, reason: String)

  var errorDescription: String? {
    switch self {
    case .noActiveSession:
      return "Não há sessão do Trégua ativa para pausar."
    case .unsupportedStrategy(let profileName):
      return "O modo de bloqueio de \(profileName) não permite pausar."
    case .alreadyPaused(let profileName):
      return "\(profileName) já está em pausa."
    case .breakActive(let profileName):
      return "Encerre o intervalo atual antes de pausar \(profileName)."
    case .schedulingFailed(let profileName, let reason):
      return "Não foi possível pausar \(profileName): \(reason)"
    }
  }
}
