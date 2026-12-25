import SwiftUI

struct SchedulePicker: View {
  @EnvironmentObject var themeManager: ThemeManager

  @Binding var schedule: BlockedProfileSchedule
  @Binding var isPresented: Bool

  private let hours: [Int] = Array(0...23)
  private let minutes: [Int] = Array(stride(from: 0, through: 55, by: 5))

  @State private var startHour: Int = 9
  @State private var startMinute: Int = 0
  @State private var endHour: Int = 10
  @State private var endMinute: Int = 0
  @State private var selectedDays: [Weekday] = []
  @State private var showStartPicker: Bool = false
  @State private var showEndPicker: Bool = false

  private let minimumDurationMinutes: Int = 60

  private var startTotalMinutes: Int { startHour * 60 + startMinute }
  private var endTotalMinutes: Int { endHour * 60 + endMinute }

  private var durationMinutes: Int {
    // If end is before start, it's a cross-day schedule
    if endTotalMinutes <= startTotalMinutes {
      // Duration spans to next day: (minutes until midnight) + (minutes from midnight to end)
      return (24 * 60 - startTotalMinutes) + endTotalMinutes
    }
    return endTotalMinutes - startTotalMinutes
  }

  private var isValid: Bool {
    !selectedDays.isEmpty && durationMinutes >= minimumDurationMinutes
  }

  private var validationMessage: String? {
    guard !isValid else { return nil }

    if selectedDays.isEmpty {
      return ""
    }

    return "O horário precisa ter pelo menos 1 hora."
  }

  private var draftSchedule: BlockedProfileSchedule {
    BlockedProfileSchedule(
      days: selectedDays,
      startHour: startHour,
      startMinute: startMinute,
      endHour: endHour,
      endMinute: endMinute
    )
  }

  private var nextStartMessage: String? {
    draftSchedule.nextStartMessage()
  }

  var body: some View {
    NavigationStack {
      Form {
        Section {
          VStack(alignment: .leading, spacing: 12) {
            HStack {
              Spacer()
              Image(systemName: "calendar.badge.clock")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
              Spacer()
            }
            .padding(.vertical, 12)

            Text(
              "Escolha quando este perfil começa e termina. Para encerrar antes, use o modo que você configurou. O horário precisa ter pelo menos 1 hora."
            )
            .font(.subheadline)
            .foregroundStyle(.primary)
            .multilineTextAlignment(.center)

            if let message = nextStartMessage {
              HStack(spacing: 8) {
                Image(systemName: "info.circle")
                  .foregroundStyle(.secondary)
                  .font(.subheadline)

                Text(message)
                  .font(.subheadline)
                  .foregroundStyle(.secondary)
              }
              .frame(maxWidth: .infinity, alignment: .center)
              .padding(.vertical, 4)
            }
          }
          .padding(.horizontal, 8)
        }

        Section {
          HStack(spacing: 12) {
            ForEach(Weekday.allCases, id: \.rawValue) { day in
              let isSelected = selectedDays.contains(day)
              Button(action: {
                if isSelected {
                  selectedDays.removeAll { $0 == day }
                } else {
                  selectedDays.append(day)
                }

                // Hide time pickers when no days are selected
                if selectedDays.isEmpty {
                  showStartPicker = false
                  showEndPicker = false
                }
              }) {
                Text(shortLabel(for: day))
                  .font(.subheadline)
                  .fontWeight(.semibold)
                  .frame(width: 40, height: 40)
                  .background(isSelected ? themeManager.themeColor : Color.clear)
                  .foregroundStyle(isSelected ? Color.white : Color.primary)
                  .overlay(
                    Circle()
                      .stroke(isSelected ? themeManager.themeColor : Color.secondary, lineWidth: 1)
                  )
                  .clipShape(Circle())
                  .accessibilityLabel(day.name)
                  .accessibilityAddTraits(isSelected ? .isSelected : [])
              }
              .buttonStyle(.plain)
            }
          }
          .frame(maxWidth: .infinity, alignment: .center)
        } header: {
          Text("Dias")
        } footer: {
          if !selectedDays.isEmpty {
            Text("Mudanças no horário levam 15 minutos para valer")
              .font(.caption)
              .foregroundStyle(.secondary)
          }
        }

        Section {
          Button(action: toggleStartPicker) {
            HStack {
              Text("Quando começa")
              Spacer()
              Text(formattedTimeString(hour: startHour, minute: startMinute))
                .foregroundStyle(.secondary)
            }
          }
          .buttonStyle(.plain)
          .disabled(selectedDays.isEmpty)

          if showStartPicker {
            timePickers(hour: $startHour, minute: $startMinute)
          }
        } header: {
          Text("Início")
        }

        Section {
          Button(action: toggleEndPicker) {
            HStack {
              Text("Quando termina")
              Spacer()
              Text(formattedTimeString(hour: endHour, minute: endMinute))
                .foregroundStyle(.secondary)
            }
          }
          .buttonStyle(.plain)
          .disabled(selectedDays.isEmpty)

          if showEndPicker {
            timePickers(hour: $endHour, minute: $endMinute)
          }
        } header: {
          Text("Término")
        } footer: {
          if let validationMessage {
            Text(validationMessage)
              .font(.caption)
              .foregroundStyle(.orange)
          }
        }

        Section {
          Button("Remover horário") {
            resetToDefault()

            applySelection()
            isPresented = false
          }
          .foregroundStyle(.red)
          .frame(maxWidth: .infinity, alignment: .center)
        }
      }
      .navigationTitle("Horário")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button(action: { isPresented = false }) {
            Image(systemName: "xmark")
          }
          .accessibilityLabel("Cancelar")
        }

        ToolbarItem(placement: .topBarTrailing) {
          Button(action: {
            applySelection()
            isPresented = false
          }) {
            Image(systemName: "checkmark")
          }
          .disabled(!isValid)
          .accessibilityLabel("Salvar")
        }
      }
      .onAppear(perform: loadFromBinding)
    }
  }

  @ViewBuilder
  private func timePickers(hour: Binding<Int>, minute: Binding<Int>) -> some View {
    HStack {
      Picker("Hora", selection: hour) {
        ForEach(hours, id: \.self) { h in
          Text(String(format: "%02d", h)).tag(h)
        }
      }
      .labelsHidden()
      .pickerStyle(.wheel)
      .frame(maxWidth: .infinity)

      Text(":")
        .font(.headline)
        .foregroundStyle(.secondary)

      Picker("Minuto", selection: minute) {
        ForEach(minutes, id: \.self) { m in
          Text(String(format: "%02d", m)).tag(m)
        }
      }
      .labelsHidden()
      .pickerStyle(.wheel)
      .frame(maxWidth: .infinity)
    }
    .font(.title3)
  }

  private func loadFromBinding() {
    // Days
    selectedDays = schedule.days

    // Start time
    startHour = schedule.startHour
    startMinute = roundedToFive(schedule.startMinute)

    // End time
    endHour = schedule.endHour
    endMinute = roundedToFive(schedule.endMinute)
  }

  private func applySelection() {
    schedule.days = selectedDays.sorted { $0.rawValue < $1.rawValue }

    schedule.startHour = startHour
    schedule.startMinute = startMinute
    schedule.endHour = endHour
    schedule.endMinute = endMinute
  }

  private func roundedToFive(_ value: Int) -> Int {
    let remainder = value % 5
    let down = value - remainder
    let up = min(value + (5 - remainder), 55)
    // Choose the nearer multiple; tie rounds up
    if remainder == 0 { return value }
    if value - down < up - value { return down }
    return up
  }

  private func shortLabel(for day: Weekday) -> String {
    switch day {
    case .sunday: return "D"
    case .monday: return "S"
    case .tuesday: return "T"
    case .wednesday: return "Q"
    case .thursday: return "Q"
    case .friday: return "S"
    case .saturday: return "S"
    }
  }

  private func formattedTimeString(hour: Int, minute: Int) -> String {
    String(format: "%02d:%02d", hour, minute)
  }

  private func toggleStartPicker() {
    withAnimation(.easeInOut) {
      showStartPicker.toggle()
      if showStartPicker { showEndPicker = false }
    }
  }

  private func toggleEndPicker() {
    withAnimation(.easeInOut) {
      showEndPicker.toggle()
      if showEndPicker { showStartPicker = false }
    }
  }

  private func resetToDefault() {
    // Reset to default values: empty days, 9h-17h
    selectedDays = []
    startHour = 9
    startMinute = 0
    endHour = 17
    endMinute = 0
  }
}

#Preview {
  @Previewable @State var isPresented: Bool = true
  @Previewable @State var schedule: BlockedProfileSchedule = .init(
    days: [],
    startHour: 9,
    startMinute: 0,
    endHour: 11,
    endMinute: 0,
    updatedAt: Date()
  )

  return SchedulePicker(schedule: $schedule, isPresented: $isPresented)
}
