//
//  ProfileSelectionIntent.swift
//  FoqosWidget
//
//  Created by Ali Waseem on 2025-03-11.
//

import AppIntents
import Foundation

// MARK: - Profile Entity for Widget Configuration
struct WidgetProfileEntity: AppEntity {
  let id: String
  let name: String

  init(id: String, name: String) {
    self.id = id
    self.name = name
  }

  static var typeDisplayRepresentation = TypeDisplayRepresentation(
    name: "Perfil"
  )

  static var defaultQuery = WidgetProfileQuery()

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(title: "\(name)")
  }
}

// MARK: - Profile Query for Widget Configuration
struct WidgetProfileQuery: EntityQuery {
  func entities(for identifiers: [WidgetProfileEntity.ID]) async throws -> [WidgetProfileEntity] {
    let profiles = try await WidgetDataStore.profiles()
    return identifiers.compactMap { id in profiles.first { $0.id == id } }
  }

  func suggestedEntities() async throws -> [WidgetProfileEntity] {
    try await WidgetDataStore.profiles()
  }

  func defaultResult() async -> WidgetProfileEntity? {
    return try? await suggestedEntities().first
  }
}

// MARK: - Widget Configuration Intent
struct ProfileSelectionIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "Selecionar perfil"
  static var description = IntentDescription("Escolha o perfil que aparece no widget")

  @Parameter(title: "Visão da atividade", default: .week)
  var activityPeriod: WidgetActivityPeriod

  @Parameter(title: "Perfil", description: "O perfil acompanhado pelo widget")
  var profile: WidgetProfileEntity?

  @Parameter(
    title: "Início rápido",
    description: "Inicia o perfil direto, sem navegar pelo app")
  var useProfileURL: Bool?

  init() {
    self.useProfileURL = false
  }

  init(profile: WidgetProfileEntity?, useProfileURL: Bool = false) {
    self.profile = profile
    self.useProfileURL = useProfileURL
  }
}
