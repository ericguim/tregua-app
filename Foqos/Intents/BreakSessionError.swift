import Foundation

enum BreakSessionError: LocalizedError, Equatable {
  case noActiveSession
  case breaksUnavailable(profileName: String)
  case pauseActive(profileName: String)
  case allowanceExhausted(profileName: String)
  case schedulingFailed(reason: String)

  var errorDescription: String? {
    switch self {
    case .noActiveSession:
      return "Inicie uma sessão do Trégua antes de fazer um intervalo."
    case .breaksUnavailable(let profileName):
      return
        "O perfil \(profileName) não permite intervalo agora. Confira os intervalos e o modo de bloqueio dele."
    case .pauseActive(let profileName):
      return "Encerre a pausa atual antes de fazer um intervalo de \(profileName)."
    case .allowanceExhausted(let profileName):
      return "Não resta tempo de intervalo em \(profileName)."
    case .schedulingFailed(let reason):
      return "Não foi possível programar o fim do intervalo: \(reason)"
    }
  }
}
