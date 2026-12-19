import SwiftUI

struct HomeHeaderView: View {
  let onSupportTapped: () -> Void
  let onSettingsTapped: () -> Void
  var showsSupportTitle = true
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
          showsSupportTitle ? "Support" : "",
          action: onSupportTapped,
          imageName: "SupportStickerLogo"
        )
        .accessibilityLabel("Support")
        RoundedButton("", action: onSettingsTapped, iconName: "gear")
          .accessibilityLabel("Settings")
      }
    }
    .padding(.trailing, 16)
    .padding(.top, 16)
  }
}

#Preview {
  HomeHeaderView(onSupportTapped: {}, onSettingsTapped: {})
}

#Preview("Sidebar") {
  HomeHeaderView(
    onSupportTapped: {}, onSettingsTapped: {}, showsSupportTitle: false, titleFont: .title2
  )
  .frame(width: 280)
}
