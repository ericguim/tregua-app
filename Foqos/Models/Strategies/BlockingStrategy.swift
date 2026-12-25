import SwiftData
import SwiftUI

enum SessionStatus {
  case started(BlockedProfileSession)
  case ended(BlockedProfiles)
  case paused
}

protocol BlockingStrategy {
  static var id: String { get }
  var name: String { get }
  var description: String { get }
  var iconAssetName: String { get }
  var color: Color { get }
  var pickerCategory: BlockingStrategyPickerCategory { get }

  var usesNFC: Bool { get }
  var usesQRCode: Bool { get }
  var hasTimer: Bool { get }
  var hasPauseMode: Bool { get }
  var startsManually: Bool { get }
  var requiresSameCodeToStop: Bool { get }
  var allowsTimedBreaks: Bool { get }
  var supportsAllowMode: Bool { get }
  var isBeta: Bool { get }
  var startViewPresentationDetents: Set<PresentationDetent> { get }

  // Callback closures session creation
  var onSessionCreation: ((SessionStatus) -> Void)? {
    get set
  }

  var onErrorMessage: ((String) -> Void)? {
    get set
  }

  func getIdentifier() -> String
  func startBlocking(
    context: ModelContext,
    profile: BlockedProfiles,
    forceStart: Bool?
  ) -> (any View)?
  func stopBlocking(context: ModelContext, session: BlockedProfileSession)
    -> (any View)?
}

enum BlockingStrategyPickerCategory: String, CaseIterable {
  case mostPopular
  case easyToStart
  case timers
  case forever
  case moreOptions

  var title: String {
    switch self {
    case .mostPopular:
      return "Mais usados"
    case .easyToStart:
      return "Fáceis de começar"
    case .timers:
      return "Com tempo"
    case .forever:
      return "Avançados"
    case .moreOptions:
      return "Mais opções"
    }
  }

  var description: String {
    switch self {
    case .mostPopular:
      return "Um objeto físico para começar e parar com intenção."
    case .easyToStart:
      return "Comece pelo app e escolha o quanto parar deve exigir de você."
    case .timers:
      return "Escolha a duração e deixe a sessão terminar sozinha."
    case .forever:
      return "Modos flexíveis, com acesso temporário e pausas com tempo."
    case .moreOptions:
      return "Outras formas de controlar uma sessão de foco."
    }
  }
}

enum BlockingStrategyTag: String, Hashable {
  case nfc
  case qr
  case timer
  case pause
  case manualStart
  case beta

  var title: String {
    switch self {
    case .nfc:
      return "NFC"
    case .qr:
      return "QR"
    case .timer:
      return "Tempo"
    case .pause:
      return "Pausa"
    case .manualStart:
      return "Início manual"
    case .beta:
      return "Beta"
    }
  }
}

struct BlockingStrategySessionAction {
  let title: String
  let systemImageName: String
  let assetImageName: String?

  static func stop(isEnabled: Bool = true) -> BlockingStrategySessionAction {
    return BlockingStrategySessionAction(
      title: isEnabled ? "Encerrar" : "Encerrar bloqueado",
      systemImageName: isEnabled ? "stop.fill" : "lock.fill",
      assetImageName: nil
    )
  }
}

extension BlockingStrategy {
  var iconAssetName: String {
    BlockingStrategyArtwork.assetName(for: getIdentifier())
  }

  var usesNFC: Bool { false }
  var usesQRCode: Bool { false }
  var hasTimer: Bool { false }
  var hasPauseMode: Bool { false }
  var startsManually: Bool { false }
  var requiresSameCodeToStop: Bool { false }
  var allowsTimedBreaks: Bool { true }
  var supportsAllowMode: Bool { true }
  var isBeta: Bool { false }
  var startViewPresentationDetents: Set<PresentationDetent> { [.medium, .large] }

  var tags: [BlockingStrategyTag] {
    var tags: [BlockingStrategyTag] = []

    if usesNFC {
      tags.append(.nfc)
    }

    if usesQRCode {
      tags.append(.qr)
    }

    if hasTimer {
      tags.append(.timer)
    }

    if hasPauseMode {
      tags.append(.pause)
    }

    if startsManually {
      tags.append(.manualStart)
    }

    if isBeta {
      tags.append(.beta)
    }

    return tags
  }

  func activeSessionAction(
    isPauseActive: Bool,
    isEnabled: Bool = true
  ) -> BlockingStrategySessionAction {
    guard isEnabled else {
      return BlockingStrategySessionAction(
        title: hasPauseMode && !isPauseActive ? "Pausa bloqueada" : "Encerrar bloqueado",
        systemImageName: "lock.fill",
        assetImageName: nil
      )
    }

    guard hasPauseMode else {
      return .stop()
    }

    return BlockingStrategySessionAction(
      title: isPauseActive ? "Encerrar" : "Pausar",
      systemImageName: isPauseActive ? "stop.fill" : "pause.fill",
      assetImageName: isPauseActive ? nil : "PauseStickerIcon"
    )
  }
}

struct BlockingStrategyIconImage: View {
  let strategy: BlockingStrategy?

  var body: some View {
    Image(strategy?.iconAssetName ?? "FoqosStickerLogo")
      .resizable()
      .scaledToFit()
  }
}
