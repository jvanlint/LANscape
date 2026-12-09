import SwiftUI

/// Picks an hour of the day, labelled in the person's clock format.
struct HourPicker: View {
    let title: String
    @Binding var hour: Int
    @Environment(\.calendar) private var calendar

    var body: some View {
        Picker(title, selection: $hour) {
            ForEach(0..<24, id: \.self) { value in
                Text(label(for: value)).tag(value)
            }
        }
        .labelsHidden()
        .fixedSize()
    }

    private func label(for value: Int) -> String {
        calendar.date(bySettingHour: value, minute: 0, second: 0, of: .now)?
            .formatted(date: .omitted, time: .shortened) ?? "\(value):00"
    }
}
