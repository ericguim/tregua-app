import SwiftUI

struct StrictNFCWriteWarningView: View {
  @EnvironmentObject private var themeManager: ThemeManager

  let profileName: String
  let onCancel: () -> Void
  let onContinue: () -> Void

  var body: some View {
    ScrollView {
      VStack(spacing: 24) {
        Image("StopStrictSticker")
          .resizable()
          .scaledToFit()
          .frame(width: 150, height: 150)
          .accessibilityHidden(true)

        VStack(spacing: 12) {
          Text("Antes de gravar")
            .font(.title2)
            .fontWeight(.bold)
            .multilineTextAlignment(.center)

          strictModeWarning
            .font(.body)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)

          Text(convenienceText)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }

        VStack(spacing: 12) {
          ActionButton(
            title: "Deixa pra lá",
            backgroundColor: themeManager.themeColor,
            iconName: "xmark"
          ) {
            onCancel()
          }

          Button(action: onContinue) {
            Text("Continuar")
              .font(.headline)
              .foregroundStyle(.primary)
              .frame(maxWidth: .infinity)
              .frame(height: 50)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(24)
      .frame(maxWidth: .infinity)
    }
  }

  private var strictModeWarning: Text {
    let baseText = Text(
      "Você já usa um seixo como desbloqueio físico de \(profileName). "
    )

    return baseText
      + Text("Não grave por cima dele")
      .fontWeight(.bold)
      + Text(
        ". Regravar pode mudar o que o Trégua lê depois e impedir o desbloqueio deste perfil. Você não precisa de outra tag para este perfil."
      )
  }

  private var convenienceText: String {
    return
      "Isto só cria um atalho: aproxime da tag, toque na notificação do iOS e o Trégua abre este perfil."
  }
}

#Preview {
  StrictNFCWriteWarningView(
    profileName: "Deep Work",
    onCancel: {},
    onContinue: {}
  )
  .environmentObject(ThemeManager())
}
