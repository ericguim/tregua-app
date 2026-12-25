import SwiftUI

private let supportURL = URL(string: "https://tregua.social/support.html")!
private let shareURL = URL(string: "https://tregua.social")!

struct HelpView: View {
  @Environment(\.dismiss) private var dismiss

  private let steps = [
    "Crie um perfil e escolha os apps que quer bloquear.",
    "Encoste o topo do iPhone no bloco Trégua para começar.",
    "Para liberar os apps, volte até o bloco e encoste de novo.",
  ]

  var body: some View {
    NavigationStack {
      Form {
        Section("Como usar") {
          ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
            Label(step, systemImage: "\(index + 1).circle")
          }
        }

        Section {
          Link(destination: supportURL) {
            Label("Central de ajuda", systemImage: "questionmark.circle")
          }
          ShareLink(item: shareURL) {
            Label("Compartilhar o Trégua", systemImage: "square.and.arrow.up")
          }
        } footer: {
          Text("Perdeu o bloco? Use o desbloqueio de emergência na tela da sessão ativa.")
        }
      }
      .navigationTitle("Ajuda")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button("Fechar", systemImage: "xmark") { dismiss() }
        }
      }
    }
  }
}

#Preview {
  HelpView()
}
