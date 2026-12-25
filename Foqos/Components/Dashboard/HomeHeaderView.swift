import SwiftUI

struct HomeHeaderView: View {
  let onHelpTapped: () -> Void
  let onSettingsTapped: () -> Void
  var showsHelpTitle = true
  var titleFont: Font = .largeTitle

  #if DEBUG
    @State private var showsTagWriter = false
  #endif

  var body: some View {
    HStack(alignment: .center) {
      AppTitle(font: titleFont)
        .lineLimit(1)
        #if DEBUG
          // Hidden tag writing mode: hold the title for 3 seconds.
          .onLongPressGesture(minimumDuration: 3) { showsTagWriter = true }
          .sheet(isPresented: $showsTagWriter) { TreguaWriterView() }
        #endif
      Spacer()
      HStack(spacing: 8) {
        RoundedButton(
          showsHelpTitle ? "Ajuda" : "",
          action: onHelpTapped,
          iconName: "questionmark.circle"
        )
        .accessibilityLabel("Ajuda")
        RoundedButton("", action: onSettingsTapped, iconName: "gear")
          .accessibilityLabel("Ajustes")
      }
    }
    .padding(.trailing, 16)
    .padding(.top, 16)
  }
}

#Preview {
  HomeHeaderView(onHelpTapped: {}, onSettingsTapped: {})
}

#Preview("Sidebar") {
  HomeHeaderView(
    onHelpTapped: {}, onSettingsTapped: {}, showsHelpTitle: false, titleFont: .title2
  )
  .frame(width: 280)
}
