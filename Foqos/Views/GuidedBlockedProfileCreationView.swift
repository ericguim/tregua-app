import FamilyControls
import SwiftData
import SwiftUI

private enum GuidedProfileStep: Int, CaseIterable, Identifiable {
  case name
  case strategy
  case apps
  case domains
  case strictUnlocks
  case schedule
  case breaks
  case strictSafeguards
  case sessionSafeguards
  case notifications
  case review

  var id: Int { rawValue }

  var title: String {
    switch self {
    case .name:
      return "Nome"
    case .strategy:
      return "Modo"
    case .apps:
      return "Apps"
    case .domains:
      return "Sites"
    case .strictUnlocks:
      return "Desbloqueios"
    case .schedule:
      return "Horário"
    case .breaks:
      return "Intervalos"
    case .strictSafeguards:
      return "Proteção"
    case .sessionSafeguards:
      return "Sessão"
    case .notifications:
      return "Notificações"
    case .review:
      return "Revisão"
    }
  }

  var introTitle: String {
    switch self {
    case .name:
      return "Dê um nome ao perfil"
    case .strategy:
      return "Escolha como começa e termina"
    case .apps:
      return "Escolha os apps e como bloqueá-los"
    case .domains:
      return "Escolha os sites e como bloqueá-los"
    case .strictUnlocks:
      return "Defina os desbloqueios físicos"
    case .schedule:
      return "Adicione um horário"
    case .breaks:
      return "Permita intervalos"
    case .strictSafeguards:
      return "Escolha a proteção da sessão"
    case .sessionSafeguards:
      return "Escolha os controles da sessão"
    case .notifications:
      return "Defina as notificações"
    case .review:
      return "Revise seu perfil"
    }
  }

  var introDescription: String {
    switch self {
    case .name:
      return "Um perfil reúne os apps, sites, horários e regras que você quer usar juntos."
    case .strategy:
      return
        "Escolha o modo de bloqueio que combina com este perfil. "
        + "Dá para combinar formas diferentes de começar e parar."
    case .apps:
      return "Selecione os apps ou categorias que este perfil deve bloquear ou permitir."
    case .domains:
      return
        "Adicione sites específicos e escolha como eles são bloqueados no Safari."
    case .strictUnlocks:
      return
        "Alguns modos aceitam qualquer seixo Trégua, QR code ou código de barras. "
        + "Aqui você exige um seixo ou código específico. Pode adicionar mais de um."
    case .schedule:
      return "O horário inicia este perfil sozinho nos dias escolhidos."
    case .breaks:
      return "O intervalo libera os apps por um tempo, sem encerrar a sessão."
    case .strictSafeguards:
      return
        "Estes ajustes dificultam burlar o bloqueio "
        + "apagando ou instalando apps."
    case .sessionSafeguards:
      return
        "Defina como a sessão pode ser encerrada e se há desbloqueio de emergência."
    case .notifications:
      return "A Atividade ao Vivo e os lembretes ajudam a acompanhar a sessão."
    case .review:
      return "Crie o perfil agora ou volte para ajustar algo."
    }
  }
}

struct GuidedBlockedProfileCreationView: View {
  @Environment(\.modelContext) private var modelContext
  @Environment(\.dismiss) private var dismiss
  @EnvironmentObject private var themeManager: ThemeManager

  let onBackFromFirst: (() -> Void)?

  @StateObject private var draft = BlockedProfileDraft()

  @State private var currentStep: GuidedProfileStep = .name
  @State private var showingActivityPicker = false
  @State private var showingDomainPicker = false
  @State private var showingSchedulePicker = false
  @State private var showingStrategyPicker = false
  @State private var alertIdentifier: AlertIdentifier?
  @State private var navigationDirection: CGFloat = 1

  private let steps = GuidedProfileStep.allCases

  private var currentStepIndex: Int {
    return steps.firstIndex(of: currentStep) ?? 0
  }

  private var isFirstStep: Bool {
    return currentStepIndex == 0
  }

  private var isLastStep: Bool {
    return currentStepIndex == steps.count - 1
  }

  private var canContinue: Bool {
    return currentStep != .name || draft.isValid
  }

  private var stepAnimation: Animation {
    .spring(response: 0.28, dampingFraction: 0.84, blendDuration: 0.04)
  }

  private var stepTransition: AnyTransition {
    let insertionEdge: Edge = navigationDirection > 0 ? .bottom : .top
    let removalEdge: Edge = navigationDirection > 0 ? .top : .bottom

    return .asymmetric(
      insertion: .move(edge: insertionEdge)
        .combined(with: .opacity)
        .combined(with: .scale(scale: 0.985, anchor: .top)),
      removal: .move(edge: removalEdge)
        .combined(with: .opacity)
    )
  }

  init(onBackFromFirst: (() -> Void)? = nil) {
    self.onBackFromFirst = onBackFromFirst
  }

  var body: some View {
    NavigationStack {
      VStack(spacing: 0) {
        ScrollView {
          VStack(alignment: .leading, spacing: 0) {
            stepIntroHeader
              .id("header-\(currentStep.id)")
              .transition(stepTransition)

            stepContent
              .id("content-\(currentStep.id)")
              .transition(stepTransition)
          }
        }
        .scrollDismissesKeyboard(.interactively)
        .animation(stepAnimation, value: currentStep)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGroupedBackground))

        stepControls
      }
      .background(Color(.systemGroupedBackground).ignoresSafeArea())
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button(action: handleBackAction) {
            Label("Voltar", systemImage: "chevron.left")
          }
        }

        ToolbarItem(placement: .topBarTrailing) {
          Button(action: { dismiss() }) {
            Image(systemName: "xmark")
          }
          .accessibilityLabel("Cancelar")
        }
      }
      .sheet(isPresented: $showingActivityPicker) {
        AppPicker(
          selection: $draft.selectedActivity,
          isPresented: $showingActivityPicker,
          allowMode: draft.enableAllowMode
        )
      }
      .sheet(isPresented: $showingDomainPicker) {
        DomainPicker(
          domains: $draft.domains,
          isPresented: $showingDomainPicker,
          allowMode: draft.enableAllowModeDomain
        )
      }
      .sheet(isPresented: $showingSchedulePicker) {
        SchedulePicker(
          schedule: $draft.schedule,
          isPresented: $showingSchedulePicker
        )
      }
      .sheet(isPresented: $showingStrategyPicker) {
        StrategyPicker(
          strategies: StrategyManager.availableStrategies,
          selectedStrategy: $draft.selectedStrategy,
          isPresented: $showingStrategyPicker
        )
      }
      .alert(item: $alertIdentifier) { alert in
        Alert(
          title: Text("Erro"),
          message: Text(alert.errorMessage ?? "Ocorreu um erro desconhecido"),
          dismissButton: .default(Text("OK"))
        )
      }
    }
  }

  private var stepIntroHeader: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("Passo \(currentStepIndex + 1) de \(steps.count)")
        .font(.caption)
        .fontWeight(.semibold)
        .foregroundStyle(.primary)
        .padding(.leading, 1)
        .contentTransition(.numericText())
        .animation(.easeInOut(duration: 0.16), value: currentStepIndex)

      Text(currentStepIntroTitle)
        .font(.largeTitle)
        .fontWeight(.bold)
        .foregroundStyle(.primary)
        .contentTransition(.interpolate)

      Text(currentStepIntroDescription)
        .font(.body)
        .foregroundStyle(.secondary)
        .lineSpacing(3)
        .contentTransition(.interpolate)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.horizontal, 20)
    .padding(.top, 20)
    .padding(.bottom, 28)
  }

  private var currentStepIntroTitle: String {
    if currentStep == .breaks && !draft.selectedStrategyAllowsTimedBreaks {
      return "Intervalos desativados"
    }

    return currentStep.introTitle
  }

  private var currentStepIntroDescription: String {
    if currentStep == .breaks && !draft.selectedStrategyAllowsTimedBreaks {
      return
        "O acesso temporário já permite aberturas rápidas, então o intervalo não é necessário."
    }

    return currentStep.introDescription
  }

  @ViewBuilder
  private var stepContent: some View {
    switch currentStep {
    case .name:
      guidedCard(title: "Nome") {
        BlockedProfileNameFields(
          draft: draft,
          disabled: false,
          showsFieldLabels: false
        )
      }

    case .strategy:
      guidedCard(title: "Modo de bloqueio") {
        BlockedProfileStrategyFields(
          draft: draft,
          showingStrategyPicker: $showingStrategyPicker,
          disabled: false,
          showsSeparators: true
        )
      }

    case .apps:
      guidedCard(title: draft.enableAllowMode ? "Apps permitidos" : "Apps bloqueados") {
        BlockedProfileAppsFields(
          draft: draft,
          showingActivityPicker: $showingActivityPicker,
          disabled: false,
          showsSeparators: true
        )
      }

    case .domains:
      guidedCard(title: draft.enableAllowModeDomain ? "Sites permitidos" : "Sites bloqueados") {
        BlockedProfileDomainsFields(
          draft: draft,
          showingDomainPicker: $showingDomainPicker,
          disabled: false,
          showsSeparators: true
        )
      }

    case .strictUnlocks:
      guidedCard(title: "Desbloqueios físicos") {
        BlockedProfileStrictUnlocksFields(draft: draft, disabled: false)
      }

    case .schedule:
      guidedCard(title: "Horário") {
        BlockedProfileScheduleFields(
          draft: draft,
          showingSchedulePicker: $showingSchedulePicker,
          disabled: false
        )
      }

    case .breaks:
      guidedCard(title: "Intervalos") {
        BlockedProfileBreaksFields(
          draft: draft,
          disabled: false,
          showsSeparators: true
        )
      }

    case .strictSafeguards:
      guidedCard(title: "Proteção da sessão") {
        BlockedProfileStrictSafeguardsFields(
          draft: draft,
          disabled: false,
          showsSeparators: true
        )
      }

    case .sessionSafeguards:
      guidedCard(title: "Opções para encerrar") {
        BlockedProfileSessionSafeguardsFields(
          draft: draft,
          disabled: false,
          showsSeparators: true
        )
      }

    case .notifications:
      guidedCard(title: "Notificações") {
        BlockedProfileNotificationsFields(
          draft: draft,
          profile: nil,
          disabled: false,
          showsSeparators: true
        )
      }

    case .review:
      guidedCard(title: "Resumo") {
        GuidedProfileReviewContent(draft: draft)
      }
    }
  }

  private func guidedCard<Content: View>(
    title: String,
    @ViewBuilder content: () -> Content
  ) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      VStack(alignment: .leading, spacing: 16) {
        content()
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, 20)
      .padding(.vertical, 18)
      .background(Color(.secondarySystemGroupedBackground))
      .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
    .padding(.horizontal, 20)
    .padding(.bottom, 28)
  }

  private var stepControls: some View {
    ActionButton(
      title: isLastStep ? "Criar perfil" : "Avançar",
      backgroundColor: themeManager.themeColor,
      isDisabled: !canContinue
    ) {
      handlePrimaryAction()
    }
    .padding(.horizontal, 20)
    .padding(.top, 12)
    .padding(.bottom, 16)
  }

  private func handlePrimaryAction() {
    if isLastStep {
      createProfile()
    } else {
      goNext()
    }
  }

  private func goNext() {
    guard currentStepIndex < steps.count - 1 else { return }
    navigationDirection = 1
    withAnimation(stepAnimation) {
      currentStep = steps[currentStepIndex + 1]
    }
  }

  private func goBack() {
    guard currentStepIndex > 0 else { return }
    navigationDirection = -1
    withAnimation(stepAnimation) {
      currentStep = steps[currentStepIndex - 1]
    }
  }

  private func handleBackAction() {
    if isFirstStep {
      onBackFromFirst?() ?? dismiss()
    } else {
      goBack()
    }
  }

  private func createProfile() {
    do {
      _ = try draft.save(existingProfile: nil, in: modelContext)
      dismiss()
    } catch {
      alertIdentifier = AlertIdentifier(id: .error, errorMessage: error.localizedDescription)
    }
  }
}

private struct GuidedProfileReviewContent: View {
  @ObservedObject var draft: BlockedProfileDraft

  var body: some View {
    VStack(spacing: 0) {
      reviewRow(title: "Nome", value: draft.name)
      reviewDivider
      reviewRow(title: "Modo", value: draft.selectedStrategy?.name ?? "NFC")
      reviewDivider
      reviewRow(
        title: "Apps", value: FamilyActivityUtil.getCountDisplayText(draft.selectedActivity))
      reviewDivider
      reviewRow(title: "Sites", value: domainSummary)
      reviewDivider
      reviewRow(title: "Horário", value: scheduleSummary)
      reviewDivider
      reviewRow(title: "Intervalos", value: breaksSummary)
      reviewDivider
      reviewRow(title: "Proteções", value: safeguardsSummary)
      reviewDivider
      reviewRow(title: "Notificações", value: notificationsSummary)
    }
  }

  private func reviewRow(title: String, value: String) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 16) {
      Text(title)
        .font(.body)
        .fontWeight(.medium)
        .foregroundStyle(.primary)
        .frame(width: 118, alignment: .leading)

      Text(value)
        .font(.body)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.trailing)
        .lineLimit(2)
        .minimumScaleFactor(0.85)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
    .padding(.vertical, 12)
  }

  private var reviewDivider: some View {
    Divider()
      .padding(.leading, 118)
  }

  private var domainSummary: String {
    if draft.domains.isEmpty {
      return "Nenhum site selecionado"
    }

    return "\(draft.domains.count) \(draft.domains.count == 1 ? "site" : "sites")"
  }

  private var scheduleSummary: String {
    return draft.schedule.days.isEmpty ? "Sem horário definido" : draft.schedule.summaryText
  }

  private var breaksSummary: String {
    if !draft.selectedStrategyAllowsTimedBreaks {
      return "Não é necessário"
    }

    guard draft.enableBreaks else {
      return "Desativado"
    }

    if draft.allowMultipleBreaks {
      return "\(draft.breakTimeInMinutes) minutos, em partes"
    }

    return "\(draft.breakTimeInMinutes) minutos"
  }

  private var safeguardsSummary: String {
    var enabled: [String] = []

    if draft.enableHardMode && draft.selectedStrategyAllowsHardMode {
      enabled.append("Modo firme: \(DateFormatters.formatMinutes(draft.hardModeDurationInMinutes))")
    }

    if draft.enableStrictMode {
      enabled.append("Apagar apps bloqueado")
    }

    if draft.enableBlockAppInstallation {
      enabled.append("Instalar apps bloqueado")
    }

    if draft.disableBackgroundStops {
      enabled.append("Só encerra pelo Trégua")
    }

    if !draft.enableEmergencyUnblock {
      enabled.append("Sem desbloqueio de emergência")
    }

    return enabled.isEmpty ? "Padrão" : enabled.joined(separator: ", ")
  }

  private var notificationsSummary: String {
    var enabled: [String] = []

    if draft.enableLiveActivity {
      enabled.append("Atividade ao Vivo")
    }

    if draft.enableBlockingWarnings {
      enabled.append("Avisar antes de bloquear")
    }

    if draft.enableReminder {
      enabled.append("Lembrete")
    }

    return enabled.isEmpty ? "Desativado" : enabled.joined(separator: ", ")
  }
}

#Preview {
  GuidedBlockedProfileCreationView()
    .environmentObject(NFCWriter())
    .environmentObject(StrategyManager())
    .modelContainer(for: BlockedProfiles.self, inMemory: true)
}
