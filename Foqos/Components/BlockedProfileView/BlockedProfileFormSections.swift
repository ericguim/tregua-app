import FamilyControls
import SwiftUI
import UserNotifications

private struct ProfileFieldDivider: View {
  var isVisible: Bool

  var body: some View {
    if isVisible {
      Divider()
    }
  }
}

struct BlockedProfileNameFields: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool
  var showsFieldLabels: Bool = true

  var body: some View {
    TextField(
      showsFieldLabels ? "Nome do perfil" : "",
      text: $draft.name,
      prompt: Text("Nome do perfil")
    )
    .textContentType(.none)
    .disabled(disabled)
  }
}

struct BlockedProfileNameSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool

  var body: some View {
    Section("Nome") {
      BlockedProfileNameFields(draft: draft, disabled: disabled)
    }
  }
}

struct BlockedProfileStrategyFields: View {
  @EnvironmentObject private var themeManager: ThemeManager

  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingStrategyPicker: Bool
  var disabled: Bool
  var showsSeparators: Bool = false

  var body: some View {
    Button(action: { showingStrategyPicker = true }) {
      HStack {
        Text("Escolher modo")
          .foregroundStyle(themeManager.themeColor)
        Spacer()
        Image(systemName: "chevron.right")
          .foregroundStyle(.gray)
      }
    }
    .disabled(disabled)

    if let selectedStrategy = draft.selectedStrategy {
      ProfileFieldDivider(isVisible: showsSeparators)

      StrategyRow(
        strategy: selectedStrategy,
        isSelected: false,
        onTap: {},
        accessoryStyle: .none
      )
      .allowsHitTesting(false)
    }
  }
}

struct BlockedProfileStrategySection: View {
  @EnvironmentObject private var themeManager: ThemeManager

  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingStrategyPicker: Bool
  var disabled: Bool
  var showsStartSettings: Bool = false
  var onUpdateStartSettings: ((StrategyStartSettingsKind) -> Void)?

  var body: some View {
    Section {
      BlockedProfileStrategyFields(
        draft: draft,
        showingStrategyPicker: $showingStrategyPicker,
        disabled: disabled
      )

      if showsStartSettings,
        let settingsKind = StrategyStartSettingsKind(strategy: draft.selectedStrategy)
      {
        Button {
          onUpdateStartSettings?(settingsKind)
        } label: {
          HStack {
            Text("Mudar ajustes de início")
              .foregroundStyle(themeManager.themeColor)
            Spacer()
            Image(systemName: "chevron.right")
              .foregroundStyle(.secondary)
          }
        }
        .disabled(disabled)

        CustomToggle(
          title: "Perguntar sempre",
          description: "Desative para usar os ajustes salvos sem perguntar.",
          isOn: $draft.askForStartSettings,
          isDisabled: disabled
        )
      }
    } header: {
      Text("Modo de bloqueio")
    }
  }
}

struct BlockedProfileAppsFields: View {
  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingActivityPicker: Bool
  var disabled: Bool
  var showsSeparators: Bool = false

  var body: some View {
    BlockedProfileAppSelector(
      selection: draft.selectedActivity,
      buttonAction: { showingActivityPicker = true },
      allowMode: draft.enableAllowMode,
      disabled: disabled
    )

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Permitir só os apps selecionados",
      description:
        "Só os apps selecionados funcionam durante a sessão. Ao ativar, sua seleção de apps bloqueados é limpa.",
      isOn: $draft.enableAllowMode,
      isDisabled: disabled || !draft.selectedStrategySupportsAllowMode,
      errorMessage: draft.selectedStrategySupportsAllowMode
        ? nil : "Não funciona junto com o acesso temporário."
    )

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Bloquear sites no Safari",
      description:
        "Bloqueia também no Safari os sites selecionados. Desativado, o Safari fica livre.",
      isOn: $draft.enableSafariBlocking,
      isDisabled: disabled
    )
    .onChange(of: draft.enableAllowMode) { _, newValue in
      draft.selectedActivity = FamilyActivitySelection(includeEntireCategory: newValue)
    }
  }
}

struct BlockedProfileAppsSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingActivityPicker: Bool
  var disabled: Bool

  var body: some View {
    Section(draft.enableAllowMode ? "Apps permitidos" : "Apps bloqueados") {
      BlockedProfileAppsFields(
        draft: draft,
        showingActivityPicker: $showingActivityPicker,
        disabled: disabled
      )
    }
  }
}

struct BlockedProfileDomainsFields: View {
  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingDomainPicker: Bool
  var disabled: Bool
  var showsSeparators: Bool = false

  var body: some View {
    BlockedProfileDomainSelector(
      domains: draft.domains,
      buttonAction: { showingDomainPicker = true },
      allowMode: draft.enableAllowModeDomain,
      disabled: disabled
    )

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Permitir só os sites selecionados",
      description:
        "Só os sites selecionados funcionam durante a sessão.",
      isOn: $draft.enableAllowModeDomain,
      isDisabled: disabled
    )

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Bloquear sites adultos",
      description:
        "Usa o filtro de conteúdo adulto da Apple durante a sessão. Você ainda pode bloquear outros sites.",
      isOn: $draft.enableAdultContentBlocking,
      isDisabled: disabled
    )
    .onChange(of: draft.enableAllowModeDomain) { _, newValue in
      if newValue {
        draft.enableAdultContentBlocking = false
      }
    }
    .onChange(of: draft.enableAdultContentBlocking) { _, newValue in
      if newValue {
        draft.enableAllowModeDomain = false
      }
    }
  }
}

struct BlockedProfileDomainsSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingDomainPicker: Bool
  var disabled: Bool

  var body: some View {
    Section(draft.enableAllowModeDomain ? "Sites permitidos" : "Sites bloqueados") {
      BlockedProfileDomainsFields(
        draft: draft,
        showingDomainPicker: $showingDomainPicker,
        disabled: disabled
      )
    }
  }
}

struct BlockedProfileStrictUnlocksFields: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool

  var body: some View {
    BlockedProfilePhysicalUnblockSelector(
      physicalUnblockItems: $draft.physicalUnblockItems,
      disabled: disabled
    )
  }
}

struct BlockedProfileStrictUnlocksSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool

  var body: some View {
    Section("Desbloqueios físicos") {
      BlockedProfileStrictUnlocksFields(draft: draft, disabled: disabled)
    }
  }
}

struct BlockedProfileScheduleFields: View {
  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingSchedulePicker: Bool
  var disabled: Bool

  var body: some View {
    BlockedProfileScheduleSelector(
      schedule: draft.schedule,
      buttonAction: { showingSchedulePicker = true },
      disabled: disabled
    )
  }
}

struct BlockedProfileScheduleSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  @Binding var showingSchedulePicker: Bool
  var disabled: Bool

  var body: some View {
    Section("Horário") {
      BlockedProfileScheduleFields(
        draft: draft,
        showingSchedulePicker: $showingSchedulePicker,
        disabled: disabled
      )
    }
  }
}

struct BlockedProfileBreaksFields: View {
  @EnvironmentObject private var themeManager: ThemeManager

  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool
  var showsSeparators: Bool = false

  private let minimumBreakDurationInMinutes = 5
  private let maximumBreakDurationInMinutes = 60

  @ViewBuilder
  var body: some View {
    if draft.selectedStrategyAllowsTimedBreaks {
      CustomToggle(
        title: "Permitir intervalos",
        description:
          "Faça um intervalo durante a sessão. Ele termina sozinho depois do tempo escolhido.",
        isOn: $draft.enableBreaks,
        isDisabled: disabled
      )

      if draft.enableBreaks {
        ProfileFieldDivider(isVisible: showsSeparators)

        breakDurationPicker

        ProfileFieldDivider(isVisible: showsSeparators)

        CustomToggle(
          title: "Permitir vários intervalos",
          description: "Faça vários intervalos até gastar o tempo total.",
          isOn: $draft.allowMultipleBreaks,
          isDisabled: disabled
        )
      }
    } else {
      ProfileFieldNotice(
        title: "Sem intervalos no acesso temporário",
        message:
          "Este modo já permite aberturas rápidas, então o perfil não precisa de intervalos."
      )
    }
  }

  private var breakDurationPicker: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Text("Duração do intervalo")

        Spacer()

        Text(DateFormatters.formatMinutes(draft.breakTimeInMinutes))
          .fontWeight(.semibold)
          .foregroundStyle(.secondary)
          .contentTransition(.numericText())
      }

      Slider(
        value: breakDurationBinding,
        in: Double(minimumBreakDurationInMinutes)...Double(maximumBreakDurationInMinutes),
        step: 5
      )
      .tint(themeManager.themeColor)
      .accessibilityValue(DateFormatters.formatMinutes(draft.breakTimeInMinutes))

      HStack {
        Text("5m")
        Spacer()
        Text("1h")
      }
      .font(.caption2)
      .foregroundStyle(.secondary)
    }
    .disabled(disabled)
  }

  private var breakDurationBinding: Binding<Double> {
    Binding(
      get: { Double(draft.breakTimeInMinutes) },
      set: { draft.breakTimeInMinutes = Int($0) }
    )
  }
}

struct BlockedProfileBreaksSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool

  var body: some View {
    Section("Intervalos") {
      BlockedProfileBreaksFields(draft: draft, disabled: disabled)
    }
  }
}

private struct ProfileFieldNotice: View {
  let title: String
  let message: String

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(title)
        .font(.subheadline)
        .fontWeight(.semibold)
        .foregroundStyle(.primary)

      Text(message)
        .font(.caption)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.vertical, 4)
  }
}

struct BlockedProfileStrictSafeguardsFields: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool
  var showsSeparators: Bool = false

  var body: some View {
    CustomToggle(
      title: "Impedir que apps sejam apagados",
      description:
        "Nenhum app pode ser apagado durante a sessão, nem o Trégua.",
      isOn: $draft.enableStrictMode,
      isDisabled: disabled
    )

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Impedir novos apps",
      description:
        "Nenhum app novo pode ser instalado durante a sessão.",
      isOn: $draft.enableBlockAppInstallation,
      isDisabled: disabled
    )
  }
}

struct BlockedProfileSessionSafeguardsFields: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool
  var showsSeparators: Bool = false

  @State private var showingEmergencyUnblockWarning = false

  var body: some View {
    BlockedProfileHardModeFields(draft: draft, disabled: disabled)

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Encerrar só pelo Trégua",
      description:
        "Impede encerrar este perfil fora do app: pela Central de Controle, por Atalhos ou por links de NFC e QR code.",
      isOn: $draft.disableBackgroundStops,
      isDisabled: disabled
    )

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Desbloqueio de emergência",
      description:
        "Permite alguns desbloqueios de emergência durante a sessão.",
      isOn: emergencyUnblockBinding,
      isDisabled: disabled
    )
    .alert("Você pode ficar sem saída", isPresented: $showingEmergencyUnblockWarning) {
      Button("Cancelar", role: .cancel) {}
      Button("Entendo os riscos", role: .destructive) {
        draft.enableEmergencyUnblock = false
      }
    } message: {
      Text(
        "Sem o desbloqueio de emergência, você perde a forma reserva de encerrar a sessão. "
          + "Se o seixo ou código exigido for perdido, quebrar ou não estiver por perto, "
          + "talvez você não consiga encerrar a sessão e fique sem acesso a apps e "
          + "recursos deste iPhone."
      )
    }
  }

  private var emergencyUnblockBinding: Binding<Bool> {
    Binding(
      get: { draft.enableEmergencyUnblock },
      set: { newValue in
        guard !newValue, draft.enableEmergencyUnblock else {
          draft.enableEmergencyUnblock = newValue
          return
        }

        showingEmergencyUnblockWarning = true
      }
    )
  }
}

struct BlockedProfileStrictSafeguardsSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool

  var body: some View {
    Section("Proteção da sessão") {
      BlockedProfileStrictSafeguardsFields(draft: draft, disabled: disabled)
    }
  }
}

struct BlockedProfileSessionSafeguardsSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  var disabled: Bool

  var body: some View {
    Section("Opções para encerrar") {
      BlockedProfileSessionSafeguardsFields(draft: draft, disabled: disabled)
    }
  }
}

struct BlockedProfileNotificationsFields: View {
  @EnvironmentObject private var strategyManager: StrategyManager
  @EnvironmentObject private var themeManager: ThemeManager
  @FocusState private var isReminderTimeFocused: Bool
  @State private var hasNotificationPermission = true

  @ObservedObject var draft: BlockedProfileDraft
  var profile: BlockedProfiles?
  var disabled: Bool
  var showsSeparators: Bool = false

  var body: some View {
    notificationFields
  }

  @ViewBuilder
  private var notificationFields: some View {
    CustomToggle(
      title: "Atividade ao Vivo",
      description:
        "Mostra o andamento da sessão na Tela Bloqueada.",
      isOn: $draft.enableLiveActivity,
      isDisabled: disabled
    )

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Avisar antes de bloquear",
      description:
        "Receba um aviso 15 minutos antes de um horário começar, ou de 1 a 5 minutos antes de um intervalo, pausa ou acesso temporário terminar.",
      isOn: $draft.enableBlockingWarnings,
      isDisabled: disabled
    )
    .task(id: draft.enableBlockingWarnings) {
      guard draft.enableBlockingWarnings else { return }
      hasNotificationPermission =
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [
          .alert, .sound,
        ])) == true
    }

    if draft.enableBlockingWarnings && !hasNotificationPermission {
      Text("Permita as notificações nos Ajustes para receber os avisos.")
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    ProfileFieldDivider(isVisible: showsSeparators)

    CustomToggle(
      title: "Lembrete",
      description:
        "Lembra você de iniciar este perfil de novo depois que ele termina.",
      isOn: $draft.enableReminder,
      isDisabled: disabled
    )

    if draft.enableReminder {
      ProfileFieldDivider(isVisible: showsSeparators)

      HStack {
        Text("Tempo do lembrete")
        Spacer()
        TextField(
          "",
          value: $draft.reminderTimeInMinutes,
          format: .number
        )
        .keyboardType(.numberPad)
        .multilineTextAlignment(.center)
        .frame(width: 58)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.secondary.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
          RoundedRectangle(cornerRadius: 8, style: .continuous)
            .stroke(
              isReminderTimeFocused
                ? themeManager.themeColor : Color.secondary.opacity(0.4),
              lineWidth: isReminderTimeFocused ? 2 : 1
            )
        }
        .focused($isReminderTimeFocused)
        .disabled(disabled)
        .font(.subheadline)
        .foregroundStyle(disabled ? Color.secondary : Color.primary)
        .accessibilityLabel("Tempo do lembrete em minutos")

        Text("minutos")
          .font(.subheadline)
          .foregroundColor(.secondary)
      }
      .listRowSeparator(.visible)

      ProfileFieldDivider(isVisible: showsSeparators)

      VStack(alignment: .leading) {
        Text("Mensagem do lembrete")
        TextField(
          "Mensagem do lembrete",
          text: $draft.customReminderMessage,
          prompt: Text(strategyManager.defaultReminderMessage(forProfile: profile)),
          axis: .vertical
        )
        .foregroundColor(.secondary)
        .lineLimit(...3)
        .onChange(of: draft.customReminderMessage) { _, newValue in
          if newValue.count > 178 {
            draft.customReminderMessage = String(newValue.prefix(178))
          }
        }
        .disabled(disabled)
      }
    }

    if !disabled {
      Button {
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
        }
      } label: {
        Text("Gerenciar notificações")
          .foregroundStyle(themeManager.themeColor)
          .font(.caption)
      }
    }
  }
}

struct BlockedProfileNotificationsSection: View {
  @ObservedObject var draft: BlockedProfileDraft
  var profile: BlockedProfiles?
  var disabled: Bool

  var body: some View {
    Section("Notificações") {
      BlockedProfileNotificationsFields(
        draft: draft,
        profile: profile,
        disabled: disabled
      )
    }
  }
}
