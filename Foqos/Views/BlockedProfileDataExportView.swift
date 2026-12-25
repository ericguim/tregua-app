import SwiftData
import SwiftUI

struct BlockedProfileDataExportView: View {
  @EnvironmentObject var themeManager: ThemeManager

  @Environment(\.modelContext) private var context

  @Query(sort: [
    SortDescriptor(\BlockedProfiles.order, order: .forward),
    SortDescriptor(\BlockedProfiles.createdAt, order: .reverse),
  ]) private
    var profiles: [BlockedProfiles]

  @State private var selectedProfileIDs: Set<UUID> = []
  @State private var content: DataExportContent = .sessions
  @State private var sortDirection: DataExportSortDirection = .ascending
  @State private var timeZone: DataExportTimeZone = .utc

  @State private var isExportPresented: Bool = false
  @State private var exportDocument: CSVDocument = .init(text: "")
  @State private var isGenerating: Bool = false
  @State private var errorMessage: String? = nil

  private var isExportDisabled: Bool {
    isGenerating || selectedProfileIDs.isEmpty
  }

  private var defaultFilename: String {
    let timestamp = Int(Date().timeIntervalSince1970)
    return "tregua_\(content.rawValue)_\(timestamp)"
  }

  var body: some View {
    NavigationStack {
      Form {
        Section(header: Text("Perfis")) {
          if profiles.isEmpty {
            Text("Nenhum perfil ainda")
              .foregroundStyle(.secondary)
          } else {
            ForEach(profiles) { profile in
              let isSelected = selectedProfileIDs.contains(profile.id)
              HStack {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                  .foregroundStyle(isSelected ? .green : .secondary)
                Text(profile.name)
                Spacer()
              }
              .contentShape(Rectangle())
              .onTapGesture { toggleSelection(for: profile.id) }
              .accessibilityAddTraits(.isButton)
            }
          }
        }

        Section(
          header: Text("Conteúdo do CSV"),
          footer: Text("Sessões antigas podem trazer só o intervalo mais recente.")
        ) {
          Picker("Incluir", selection: $content) {
            Text("Sessões").tag(DataExportContent.sessions)
            Text("Cada intervalo").tag(DataExportContent.breaks)
          }
        }

        Section(
          header: Text("Ordenação"),
          footer: Text("Define a ordem das sessões no CSV pelo horário de início.")
        ) {
          Picker("Ordem", selection: $sortDirection) {
            Text("Mais antigas primeiro").tag(DataExportSortDirection.ascending)
            Text("Mais recentes primeiro").tag(DataExportSortDirection.descending)
          }
          .pickerStyle(.menu)
        }

        Section(
          header: Text("Data e hora"),
          footer: Text(
            "Escolha como as datas são exportadas. UTC funciona em qualquer ferramenta. Local usa o fuso do aparelho. Todas seguem o padrão ISO 8601."
          )
        ) {
          Picker("Fuso horário", selection: $timeZone) {
            Text("UTC").tag(DataExportTimeZone.utc)
            Text("Local").tag(DataExportTimeZone.local)
          }
          .pickerStyle(.menu)
        }

        ActionButton(
          title: "Exportar como CSV",
          backgroundColor: themeManager.themeColor,
          isLoading: isGenerating,
          isDisabled: isExportDisabled
        ) {
          generateAndExport()
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
      }
      .navigationTitle("Exportar dados")
      .navigationBarTitleDisplayMode(.inline)
      .fileExporter(
        isPresented: $isExportPresented,
        document: exportDocument,
        contentType: .commaSeparatedText,
        defaultFilename: defaultFilename,
        onCompletion: { result in
          if case .failure(let error) = result {
            errorMessage = error.localizedDescription
          }
        }
      )
      .alert(
        "Erro ao exportar",
        isPresented: Binding(
          get: { errorMessage != nil },
          set: { if !$0 { errorMessage = nil } }
        )
      ) {
        Button("OK", role: .cancel) { errorMessage = nil }
      } message: {
        Text(errorMessage ?? "Erro desconhecido")
      }
    }
  }

  private func toggleSelection(for id: UUID) {
    if selectedProfileIDs.contains(id) {
      selectedProfileIDs.remove(id)
    } else {
      selectedProfileIDs.insert(id)
    }
  }

  private func generateAndExport() {
    isGenerating = true
    do {
      let csv = try DataExporter.exportSessionsCSV(
        forProfileIDs: Array(selectedProfileIDs),
        in: context,
        sortDirection: sortDirection,
        timeZone: timeZone,
        content: content
      )
      exportDocument = CSVDocument(text: csv)
      isExportPresented = true
    } catch {
      errorMessage = error.localizedDescription
    }
    isGenerating = false
  }
}

#Preview {
  BlockedProfileDataExportView()
    .modelContainer(for: [BlockedProfiles.self, BlockedProfileSession.self], inMemory: true)
}
