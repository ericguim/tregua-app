import SwiftUI

struct BlockedProfileDomainSelector: View {
  @EnvironmentObject var themeManager: ThemeManager

  var domains: [String]
  var buttonAction: () -> Void
  var allowMode: Bool = false
  var disabled: Bool = false
  var disabledText: String?

  private var title: String {
    return allowMode ? "Permitidos" : "Bloqueados"
  }

  private var domainCount: Int {
    return domains.count
  }

  private var buttonText: String {
    return allowMode
      ? "Selecionar sites permitidos"
      : "Selecionar sites bloqueados"
  }

  var body: some View {
    Button(action: buttonAction) {
      HStack {
        Text(buttonText)
          .foregroundStyle(themeManager.themeColor)
        Spacer()
        Image(systemName: "chevron.right")
          .foregroundStyle(.gray)
      }
    }
    .disabled(disabled)

    if let disabledText = disabledText, disabled {
      Text(disabledText)
        .foregroundStyle(.red)
        .padding(.top, 4)
        .font(.caption)
    } else if domainCount == 0 {
      Text("Nenhum site selecionado")
        .foregroundStyle(.gray)
    } else {
      Text(domainCount == 1 ? "1 site selecionado" : "\(domainCount) sites selecionados")
        .font(.footnote)
        .foregroundStyle(.gray)
        .padding(.top, 4)
    }
  }
}

#Preview {
  VStack(spacing: 20) {
    BlockedProfileDomainSelector(
      domains: ["example.com", "test.org"],
      buttonAction: {}
    )

    BlockedProfileDomainSelector(
      domains: [],
      buttonAction: {},
      allowMode: true
    )

    BlockedProfileDomainSelector(
      domains: ["example.com"],
      buttonAction: {},
      disabled: true,
      disabledText: "Disable the current session to edit domains"
    )
  }
  .padding()
}
