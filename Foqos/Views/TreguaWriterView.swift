#if DEBUG
  import SwiftUI

  /// Hidden tag writing mode (debug builds only). Opened by holding the app
  /// title on the home screen for 3 seconds.
  struct TreguaWriterView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var writer = TreguaTagWriter()

    @State private var baseURL = TreguaDevConfig.apiBaseURL
    @State private var token = TreguaDevConfig.adminToken ?? ""
    @State private var publicKey: String? = nil
    @State private var batches: [TreguaAdminAPI.Batch] = []
    @State private var batchID: Int64? = nil
    @State private var newBatchName = ""
    @State private var lockTags = false
    @State private var written: [TreguaTagWriter.Written] = []
    @State private var message: String? = nil
    @State private var isBusy = false
    @State private var usingTestKey = TreguaDevConfig.publicKeyOverride != nil

    private var api: TreguaAdminAPI { TreguaAdminAPI(baseURL: baseURL, token: token) }

    var body: some View {
      NavigationStack {
        Form {
          Section {
            TextField("http://SeuMac.local:8080", text: $baseURL)
              .textInputAutocapitalization(.never)
              .autocorrectionDisabled()
              .keyboardType(.URL)
            SecureField("ADMIN_TOKEN", text: $token)
            Button(publicKey == nil ? "Conectar" : "Reconectar") { connect() }
              .disabled(isBusy || baseURL.isEmpty || token.isEmpty)
          } header: {
            Text("API")
          } footer: {
            if publicKey != nil {
              Text("Conectado. Este aparelho agora confere as tags com a chave desta API.")
            }
          }

          if publicKey != nil {
            Section("Lote") {
              Picker("Lote", selection: $batchID) {
                Text("Escolha").tag(Int64?.none)
                ForEach(batches) { batch in
                  Text(batch.name).tag(Int64?.some(batch.id))
                }
              }
              HStack {
                TextField("Novo lote (ex.: lote-01)", text: $newBatchName)
                  .textInputAutocapitalization(.never)
                  .autocorrectionDisabled()
                Button("Criar") { createBatch() }
                  .disabled(isBusy || newBatchName.trimmingCharacters(in: .whitespaces).isEmpty)
              }
            }

            Section {
              Toggle("Travar as tags", isOn: $lockTags)
              Button {
                writeTag()
              } label: {
                Label(writer.isWriting ? "Gravando…" : "Gravar tag", systemImage: "wave.3.right")
              }
              .disabled(batchID == nil || writer.isWriting)
            } header: {
              Text("Gravação")
            } footer: {
              Text(
                lockTags
                  ? "Travar é permanente: a tag nunca mais poderá ser regravada. Use só em tags que vão ser vendidas."
                  : "Sem travar, a tag pode ser regravada. Bom para testes."
              )
            }
          }

          if let message {
            Section { Text(message).foregroundStyle(.secondary) }
          }

          if !written.isEmpty {
            Section("Gravadas agora (\(written.count))") {
              ForEach(written.reversed()) { tag in
                HStack {
                  Text(tag.uid).font(.system(.body, design: .monospaced))
                  Spacer()
                  if tag.alreadyLocked {
                    Text("já travada").foregroundStyle(.secondary)
                  } else if tag.locked {
                    Image(systemName: "lock.fill")
                  }
                }
              }
            }
          }

          if usingTestKey {
            Section {
              Button("Voltar para a chave de produção", role: .destructive) {
                TreguaDevConfig.publicKeyOverride = nil
                usingTestKey = false
                publicKey = nil
              }
            } footer: {
              Text("Enquanto a chave desta API estiver em uso, só tags assinadas por ela funcionam.")
            }
          }
        }
        .navigationTitle("Gravar tags")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("Fechar") { dismiss() } }
        }
      }
    }

    private func connect() {
      TreguaDevConfig.apiBaseURL = baseURL
      baseURL = TreguaDevConfig.apiBaseURL
      TreguaDevConfig.adminToken = token
      run {
        let key = try await api.publicKey()
        let list = try await api.batches()
        TreguaDevConfig.publicKeyOverride = key
        publicKey = key
        usingTestKey = true
        batches = list
        if batchID == nil { batchID = list.last?.id }
        message = "\(list.count) lote(s) na API."
      }
    }

    private func createBatch() {
      let name = newBatchName.trimmingCharacters(in: .whitespaces)
      run {
        let batch = try await api.createBatch(name: name)
        batches.append(batch)
        batchID = batch.id
        newBatchName = ""
        message = "Lote \(batch.name) criado."
      }
    }

    private func writeTag() {
      guard let batchID, let publicKey else { return }
      message = nil
      writer.write(api: api, batchID: batchID, publicKey: publicKey, lock: lockTags) { result in
        switch result {
        case .success(let tag):
          written.append(tag)
          message = "Tag \(tag.uid) gravada" + (tag.locked ? " e travada." : ".")
        case .failure(let error):
          message = error.localizedDescription
        }
      }
    }

    private func run(_ work: @escaping @MainActor () async throws -> Void) {
      isBusy = true
      Task { @MainActor in
        defer { isBusy = false }
        do { try await work() } catch { message = error.localizedDescription }
      }
    }
  }
#endif
