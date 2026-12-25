import Foundation

enum FoqosControlError: LocalizedError, Equatable {
  case appUnavailable
  case profileUnavailable
  case anotherProfileActive
  case backgroundStopDisabled
  case sessionChanged
  case actionFailed(String)

  static func requireAppProcess() throws {
    #if FOQOS_WIDGET_EXTENSION
      throw FoqosControlError.appUnavailable
    #endif
  }

  var errorDescription: String? {
    switch self {
    case .appUnavailable:
      return "Abra o Trégua e tente usar o controle de novo."
    case .profileUnavailable:
      return "Escolha um perfil do Trégua nos ajustes deste controle."
    case .anotherProfileActive:
      return "Outro perfil do Trégua já está ativo."
    case .backgroundStopDisabled:
      return "Este perfil só pode ser encerrado dentro do Trégua."
    case .sessionChanged:
      return "A sessão ativa mudou. Tente usar o controle de novo."
    case .actionFailed(let message):
      return message
    }
  }
}
