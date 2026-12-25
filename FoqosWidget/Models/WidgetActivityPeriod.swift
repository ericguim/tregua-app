import AppIntents

enum WidgetActivityPeriod: String, AppEnum {
  case week
  case month

  static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Visão da atividade")
  static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [
    .week: "Gráfico da semana",
    .month: "Calendário do mês",
  ]
}
