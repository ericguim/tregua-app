import FamilyControls
import SwiftUI

struct AppPicker: View {
  @EnvironmentObject private var themeManager: ThemeManager

  let stateUpdateTimer = Timer.publish(every: 1, on: .main, in: .common)
    .autoconnect()

  @Binding var selection: FamilyActivitySelection
  @Binding var isPresented: Bool

  var allowMode: Bool = false

  @State private var updateFlag: Bool = false
  @State private var refreshID: UUID = UUID()
  @State private var showLimitInfo: Bool = false
  @State private var showLimitAlert: Bool = false

  private var selectedCount: Int {
    return FamilyActivityUtil.countSelectedActivities(selection, allowMode: allowMode)
  }

  private var detailedMessage: String {
    return allowMode
      ? "Cada app dentro de uma categoria conta para o limite de 50 apps da Apple."
      : "Selecione até 50 apps ou categorias. Cada categoria conta como um item."
  }

  private var isOverLimit: Bool {
    return selectedCount > 50
  }

  private func handleDone() {
    if isOverLimit {
      showLimitAlert = true
    } else {
      isPresented = false
    }
  }

  var body: some View {
    NavigationStack {
      ZStack {
        Text(verbatim: "Atualizando a lista...")
          .foregroundStyle(.clear)
          .accessibilityHidden(true)
          .opacity(updateFlag ? 1 : 0)

        FamilyActivityPicker(selection: $selection)
          .id(refreshID)
      }
      .background(Color(.systemGroupedBackground).ignoresSafeArea())
      .tint(themeManager.themeColor)
      .onReceive(stateUpdateTimer) { _ in
        updateFlag.toggle()
      }
      .navigationBarTitleDisplayMode(.inline)
      .toolbarBackground(Color(.systemGroupedBackground), for: .navigationBar)
      .toolbarBackground(.visible, for: .navigationBar)
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button(action: { refreshID = UUID() }) {
            Image(systemName: "arrow.clockwise")
          }
          .accessibilityLabel("Atualizar")
        }

        ToolbarItem(placement: .principal) {
          Button(action: { showLimitInfo = true }) {
            HStack(spacing: 5) {
              Text("\(selectedCount)")
                .fontWeight(.semibold)
                .foregroundStyle(isOverLimit ? Color.red : themeManager.themeColor)

              Text("/ 50")
                .foregroundStyle(.secondary)

              Image(systemName: "info.circle")
                .font(.caption)
                .foregroundStyle(isOverLimit ? Color.red : themeManager.themeColor)
            }
            .font(.subheadline)
            .monospacedDigit()
          }
          .accessibilityLabel("\(selectedCount) de 50 itens selecionados")
          .accessibilityHint("Mostra os detalhes do limite de seleção")
        }

        ToolbarItem(placement: .topBarTrailing) {
          Button(action: handleDone) {
            Image(systemName: "checkmark")
          }
          .accessibilityLabel("Concluir")
        }
      }
      .alert("Limite de 50 apps da Apple", isPresented: $showLimitInfo) {
        Button("OK", role: .cancel) {}
      } message: {
        Text(detailedMessage)
      }
      .alert("Acima do limite de 50", isPresented: $showLimitAlert) {
        Button("Cancelar", role: .cancel) {}
        Button("OK") {
          isPresented = false
        }
      } message: {
        Text(
          "Você selecionou mais de 50 apps e sites. A Apple limita a 50, e o bloqueio pode falhar acima disso."
        )
      }
    }
  }
}

#if DEBUG
  struct AppPicker_Previews: PreviewProvider {
    static var previews: some View {
      AppPicker(
        selection: .constant(FamilyActivitySelection()),
        isPresented: .constant(true)
      )
      .environmentObject(ThemeManager.shared)
    }
  }
#endif
