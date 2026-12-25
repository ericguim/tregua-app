import AppIntents
import SwiftUI
import WidgetKit

struct BreakSessionControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(
      kind: "FoqosBreakSessionControl", provider: BreakSessionControlProvider()
    ) { state in
      ControlWidgetToggle(
        "Intervalo do Trégua", isOn: state.isBreakActive,
        action: BreakControlIntent(sessionID: state.session?.id ?? "")
      ) { isOnBreak in
        Label(
          isOnBreak ? "Em intervalo" : (state.session == nil ? "Sem sessão" : "Iniciar intervalo"),
          systemImage: "cup.and.saucer.fill"
        )
        .controlWidgetActionHint(isOnBreak ? "Encerrar intervalo" : "Iniciar intervalo")
      }
      .tint(.orange)
    }
    .displayName("Intervalo do Trégua")
    .description("Inicia ou encerra um intervalo na sessão ativa, usando o tempo que resta.")
  }
}

struct BreakSessionControlProvider: ControlValueProvider {
  var previewValue: FoqosControlState { FoqosControlState(session: nil) }

  func currentValue() async throws -> FoqosControlState {
    FoqosControlState(session: SharedData.getActiveSharedSession())
  }
}
