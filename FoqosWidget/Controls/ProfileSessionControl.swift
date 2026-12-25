import AppIntents
import SwiftUI
import WidgetKit

struct ProfileSessionControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    AppIntentControlConfiguration(
      kind: "FoqosProfileSessionControl", provider: ProfileSessionControlProvider()
    ) { state in
      ControlWidgetToggle(
        state.name,
        isOn: state.isActive,
        action: ProfileControlIntent(profileID: state.profileID)
      ) { isActive in
        Label(isActive ? "Ativo" : "Iniciar", systemImage: state.icon.systemImage)
          .controlWidgetActionHint(isActive ? "Encerrar perfil" : "Iniciar perfil")
      }
      .tint(.green)
    }
    .displayName("Perfil do Trégua")
    .description(
      "Inicia um perfil, ou encerra quando o perfil permite encerrar fora do app."
    )
    .promptsForUserConfiguration()
  }
}

struct ProfileSessionControlConfiguration: ControlConfigurationIntent {
  static var title: LocalizedStringResource = "Escolher perfil"

  @Parameter(title: "Perfil") var profile: WidgetProfileEntity?
  @Parameter(title: "Ícone", default: .hourglass) var icon: FoqosControlIcon
}

struct ProfileSessionControlProvider: AppIntentControlValueProvider {
  struct Value {
    var profileID: String
    var name: String
    var isActive: Bool
    var icon: FoqosControlIcon
  }

  func previewValue(configuration: ProfileSessionControlConfiguration) -> Value {
    Value(
      profileID: configuration.profile?.id ?? "",
      name: configuration.profile?.name ?? "Perfil do Trégua", isActive: false,
      icon: configuration.icon
    )
  }

  func currentValue(configuration: ProfileSessionControlConfiguration) async throws -> Value {
    let profiles = try await WidgetDataStore.profiles()
    let profile = profiles.first { $0.id == configuration.profile?.id }
    let state = FoqosControlState(session: SharedData.getActiveSharedSession())
    return Value(
      profileID: profile?.id ?? "", name: profile?.name ?? "Escolher perfil",
      isActive: state.isProfileActive(profile?.id), icon: configuration.icon
    )
  }
}
