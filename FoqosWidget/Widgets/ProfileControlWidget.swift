import AppIntents
import SwiftUI
import WidgetKit

struct ProfileControlWidget: Widget {
  let kind = "ProfileControlWidget"

  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: kind, intent: ProfileSelectionIntent.self, provider: ProfileControlProvider()
    ) { entry in
      ProfileWidgetEntryView(entry: entry)
        .containerBackground(for: .widget) {
          ProfileWidgetBackground()
        }
    }
    .configurationDisplayName("Perfil do Trégua")
    .description(
      "Seu foco num relance: gráfico da semana, calendário do mês e seu perfil nas cores do tema."
    )
    .supportedFamilies([
      .systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline,
    ])
  }
}
