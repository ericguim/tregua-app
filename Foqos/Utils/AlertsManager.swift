import Combine
import FamilyControls
import Foundation

class AlertsManager: ObservableObject {
  static let shared = AlertsManager()

  @Published var alerts: [HomeAlert] = []
  @Published var selectedAlert: HomeAlert?

  func refreshAlerts(
    profiles: [BlockedProfiles],
    authorizationStatus: AuthorizationStatus
  ) {
    var updatedAlerts: [HomeAlert] = []

    if authorizationStatus != .approved {
      updatedAlerts.append(
        HomeAlert(
          type: .screenTimeAccess,
          title: "Acesso ao Tempo de Uso necessário",
          message: "O bloqueio fica parado até o acesso voltar.",
          detailMessage:
            "O Trégua precisa de acesso ao Tempo de Uso para bloquear apps e sites. Libere o acesso para voltar a bloquear.",
          primaryActionTitle: "Permitir acesso ao Tempo de Uso",
          iconName: "exclamationmark.shield.fill"
        ))
    }

    updatedAlerts.append(
      contentsOf:
        profiles
        .filter { $0.scheduleIsOutOfSync }
        .map { profile in
          HomeAlert(
            type: .scheduleOutOfSync(profileId: profile.id),
            title: "O horário precisa de reparo",
            message: "O horário de \(profile.name) não está funcionando.",
            detailMessage:
              "O horário de \(profile.name) está salvo, mas o iOS parou de acompanhá-lo. Isso costuma acontecer quando há outro app de bloqueio em uso. Recomendamos desativar o outro app.",
            primaryActionTitle: "Corrigir horário",
            iconName: "calendar.badge.exclamationmark"
          )
        }
    )

    alerts = updatedAlerts
    clearSelectedAlertIfResolved()
  }

  func present(_ alert: HomeAlert) {
    selectedAlert = alert
  }

  func disabledReason(
    for alert: HomeAlert,
    profiles: [BlockedProfiles],
    isBlocking: Bool
  ) -> String? {
    switch alert.type {
    case .screenTimeAccess:
      return nil
    case .scheduleOutOfSync(let profileId):
      if profile(with: profileId, in: profiles) == nil {
        return "O perfil afetado não foi encontrado."
      }

      if isBlocking {
        return "Encerre o perfil ativo antes de corrigir este horário."
      }

      return nil
    }
  }

  func canRunPrimaryAction(
    for alert: HomeAlert,
    profiles: [BlockedProfiles],
    isBlocking: Bool
  ) -> Bool {
    return disabledReason(for: alert, profiles: profiles, isBlocking: isBlocking) == nil
  }

  func runPrimaryAction(
    for alert: HomeAlert,
    profiles: [BlockedProfiles],
    isBlocking: Bool,
    requestAuthorizer: RequestAuthorizer,
    onScheduleRepaired: () -> Void
  ) {
    guard canRunPrimaryAction(for: alert, profiles: profiles, isBlocking: isBlocking) else {
      return
    }

    switch alert.type {
    case .screenTimeAccess:
      requestAuthorizer.requestAuthorization()
    case .scheduleOutOfSync(let profileId):
      guard let profile = profile(with: profileId, in: profiles) else { return }
      DeviceActivityCenterUtil.scheduleTimerActivity(for: profile)
      onScheduleRepaired()
    }
  }

  private func clearSelectedAlertIfResolved() {
    guard let selectedAlert else { return }
    if !alerts.contains(where: { $0.id == selectedAlert.id }) {
      self.selectedAlert = nil
    }
  }

  private func profile(with id: UUID, in profiles: [BlockedProfiles]) -> BlockedProfiles? {
    return profiles.first { $0.id == id }
  }
}
