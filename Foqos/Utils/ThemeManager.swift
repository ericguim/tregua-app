import SwiftUI
import WidgetKit

class ThemeManager: ObservableObject {
  static let shared = ThemeManager()

  // Single source of truth for all theme colors
  static let availableColors: [(name: String, color: Color)] = [
    ("Terracota", Color(hex: "#c8693a")),
    ("Roxo", Color(hex: "#894fa3")),
    ("Azul oceano", Color(hex: "#007aff")),
    ("Menta", Color(hex: "#00c6bf")),
    ("Limão", Color(hex: "#7fd800")),
    ("Coral", Color(hex: "#ff5966")),
    ("Rosa-choque", Color(hex: "#ff2da5")),
    ("Tangerina", Color(hex: "#ff9300")),
    ("Lavanda", Color(hex: "#ba8eff")),
    ("Vinho", Color(hex: "#7a1e3a")),
    ("Verde floresta", Color(hex: "#0b6e4f")),
    ("Rosa neon", Color(hex: "#ff6ec7")),
    ("Verde-limão elétrico", Color(hex: "#ccff00")),
    ("Uva neon", Color(hex: "#b026ff")),
    ("Ardósia", Color(hex: "#708090")),
    ("Arenito", Color(hex: "#c4a77d")),
    ("Azul meia-noite", Color(hex: "#191970")),
    ("Cereja", Color(hex: "#de3163")),
    ("Turquesa", Color(hex: "#40e0d0")),
    ("Dourado", Color(hex: "#ffb347")),
  ]

  private static let defaultColorName = "Terracota"

  @AppStorage(
    "foqosThemeColorName", store: UserDefaults(suiteName: "group.social.tregua.app"))
  private var themeColorName: String = defaultColorName

  var selectedColorName: String {
    get { themeColorName }
    set {
      themeColorName = newValue
      objectWillChange.send()
      WidgetCenter.shared.reloadTimelines(ofKind: "ProfileControlWidget")
    }
  }

  var themeColor: Color {
    Self.color(named: themeColorName)
  }

  static func color(named name: String?) -> Color {
    availableColors.first(where: { $0.name == name })?.color
      ?? Self.availableColors.first!.color
  }

  func setTheme(named name: String) {
    selectedColorName = name
  }
}

extension Color {
  init(hex: String) {
    let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    var int: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&int)
    let a: UInt64
    let r: UInt64
    let g: UInt64
    let b: UInt64
    switch hex.count {
    case 3:  // RGB (12-bit)
      (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
    case 6:  // RGB (24-bit)
      (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
    case 8:  // ARGB (32-bit)
      (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
    default:
      (a, r, g, b) = (1, 1, 1, 0)
    }

    self.init(
      .sRGB,
      red: Double(r) / 255,
      green: Double(g) / 255,
      blue: Double(b) / 255,
      opacity: Double(a) / 255
    )
  }

  func toHex() -> String? {
    let uiColor = UIColor(self)
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0

    guard uiColor.getRed(&r, green: &g, blue: &b, alpha: &a) else {
      return nil
    }

    let rgb: Int = (Int)(r * 255) << 16 | (Int)(g * 255) << 8 | (Int)(b * 255) << 0

    return String(format: "#%06x", rgb)
  }
}
