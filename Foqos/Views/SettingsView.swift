import FamilyControls
import SwiftData
import SwiftUI

struct SettingsView: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(\.modelContext) private var context
  @EnvironmentObject var themeManager: ThemeManager
  @EnvironmentObject var requestAuthorizer: RequestAuthorizer
  @EnvironmentObject var strategyManager: StrategyManager

  @State private var showResetBlockingAlert = false
  #if DEBUG
    @State private var showDebugView = false
  #endif

  private var appVersion: String {
    Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
      ?? "1.0"
  }

  var body: some View {
    NavigationStack {
      Form {
        Section("Tema") {
          HStack {
            Image(systemName: "paintpalette.fill")
              .foregroundStyle(themeManager.themeColor)
              .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
              Text("Aparência")
                .font(.headline)
              Text("Deixe o app com a sua cara")
                .font(.caption)
                .foregroundStyle(.secondary)
            }
          }
          .padding(.vertical, 8)

          Picker("Cor do tema", selection: $themeManager.selectedColorName) {
            ForEach(ThemeManager.availableColors, id: \.name) { colorOption in
              HStack {
                Circle()
                  .fill(colorOption.color)
                  .frame(width: 20, height: 20)
                Text(colorOption.name)
              }
              .tag(colorOption.name)
            }
          }
          .onChange(of: themeManager.selectedColorName) { _, _ in
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          }
        }

        Section("Ajuda") {
          Link(destination: URL(string: "https://tregua.social/support.html")!) {
            HStack {
              VStack(alignment: .leading, spacing: 2) {
                Text("Central de ajuda")
                  .foregroundColor(.primary)
                Text("Guias e dúvidas comuns")
                  .font(.caption)
                  .foregroundColor(.secondary)
              }
              Spacer()
              Image(systemName: "arrow.up.right.square")
                .foregroundColor(.secondary)
            }
          }

          Link(destination: URL(string: "https://tregua.social/support.html#safari")!) {
            HStack {
              Text("Bloquear o Safari e os Ajustes")
                .foregroundColor(.primary)
              Spacer()
              Image(systemName: "arrow.up.right.square")
                .foregroundColor(.secondary)
            }
          }

          #if DEBUG
            HStack {
              Text("Modo de depuração")
                .foregroundColor(.primary)
              Spacer()
              Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
            }
            .onTapGesture {
              showDebugView = true
            }
          #endif

          if !strategyManager.isBlocking {
            Button {
              showResetBlockingAlert = true
            } label: {
              Text("Corrigir bloqueio travado")
                .foregroundColor(themeManager.themeColor)
            }
          }
        }

        Section("Sobre") {
          HStack {
            Text("Versão")
              .foregroundStyle(.primary)
            Spacer()
            Text("v\(appVersion)")
              .foregroundStyle(.secondary)
          }

          HStack {
            Text("Acesso ao Tempo de Uso")
              .foregroundStyle(.primary)
            Spacer()
            HStack(spacing: 8) {
              Circle()
                .fill(requestAuthorizer.getAuthorizationStatus() == .approved ? .green : .red)
                .frame(width: 8, height: 8)
              Text(
                requestAuthorizer.getAuthorizationStatus() == .approved
                  ? "Permitido" : "Não permitido"
              )
              .foregroundStyle(.secondary)
              .font(.subheadline)
            }
          }

          NavigationLink("Licenças e créditos") { LicensesView() }
        }

      }
      .navigationTitle("Ajustes")
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button(action: { dismiss() }) {
            Image(systemName: "xmark")
          }
          .accessibilityLabel("Fechar")
        }
      }
      .alert("Corrigir bloqueio travado?", isPresented: $showResetBlockingAlert) {
        Button("Cancelar", role: .cancel) {}
        Button("Corrigir", role: .destructive) {
          strategyManager.resetBlockingState(context: context)
        }
      } message: {
        Text(
          "Remove bloqueios que ficaram presos neste iPhone. Seus perfis e seu histórico são mantidos."
        )
      }
      #if DEBUG
        .sheet(isPresented: $showDebugView) {
          DebugView()
        }
      #endif
    }
  }
}

#Preview {
  SettingsView()
    .environmentObject(ThemeManager.shared)
    .environmentObject(RequestAuthorizer())
    .environmentObject(StrategyManager.shared)
    .modelContainer(for: BlockedProfiles.self, inMemory: true)
}
