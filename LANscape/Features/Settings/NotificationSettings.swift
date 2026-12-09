import SwiftUI

/// Which alerts to send, their thresholds, and quiet hours.
struct NotificationSettings: View {
    @AppStorage(PrefKey.notifyLatency) private var latency = true
    @AppStorage(PrefKey.latencyThreshold) private var latencyThreshold = 30
    @AppStorage(PrefKey.notifyLoss) private var loss = true
    @AppStorage(PrefKey.lossThreshold) private var lossThreshold = 2.0
    @AppStorage(PrefKey.notifyInternetDown) private var internetDown = true
    @AppStorage(PrefKey.notifyDeviceOffline) private var deviceOffline = true
    @AppStorage(PrefKey.notifyDFS) private var dfs = true
    @AppStorage(PrefKey.notifyFirmware) private var firmware = true
    @AppStorage(PrefKey.notifyNewClient) private var newClient = false
    @AppStorage(PrefKey.quietEnabled) private var quiet = true
    @AppStorage(PrefKey.quietStart) private var quietStart = 23
    @AppStorage(PrefKey.quietEnd) private var quietEnd = 7

    var body: some View {
        Form {
            Section("Internet") {
                LabeledContent {
                    HStack {
                        Picker("Threshold", selection: $latencyThreshold) {
                            ForEach([20, 30, 50, 80, 100], id: \.self) { Text("\($0) ms").tag($0) }
                        }
                        .labelsHidden()
                        .fixedSize()
                        .disabled(!latency)
                        Toggle("High latency", isOn: $latency).labelsHidden()
                    }
                } label: {
                    Text("High latency")
                    Text("When latency stays above")
                }
                LabeledContent {
                    HStack {
                        Picker("Threshold", selection: $lossThreshold) {
                            ForEach([1.0, 2.0, 5.0, 10.0], id: \.self) { Text(Format.percent($0)).tag($0) }
                        }
                        .labelsHidden()
                        .fixedSize()
                        .disabled(!loss)
                        Toggle("Packet loss", isOn: $loss).labelsHidden()
                    }
                } label: {
                    Text("Packet loss")
                    Text("When loss over 5 minutes is above")
                }
                Toggle("Internet down", isOn: $internetDown)
            }

            Section("Network") {
                Toggle("A UniFi device goes offline", isOn: $deviceOffline)
                Toggle("Radar moves an AP off a DFS channel", isOn: $dfs)
                Toggle("Firmware update available", isOn: $firmware)
                Toggle("A new device joins your network", isOn: $newClient)
            }

            Section {
                LabeledContent("Hold alerts overnight") {
                    HStack {
                        HourPicker(title: String(localized: "From"), hour: $quietStart)
                        Text(verbatim: "–")
                        HourPicker(title: String(localized: "To"), hour: $quietEnd)
                        Toggle("Quiet hours", isOn: $quiet).labelsHidden()
                    }
                }
            } header: {
                Text("Quiet hours")
            } footer: {
                Text("“Internet down” still comes through during quiet hours. Everything else is held and delivered as one summary in the morning.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
