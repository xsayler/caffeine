import SwiftUI

struct PopoverView: View {
    @ObservedObject var manager: CaffeineManager

    var body: some View {
        VStack(spacing: 0) {
            mainToggle
                .padding(16)

            Divider()

            durationSection
                .padding(16)

            if manager.isEnabled, manager.duration != .indefinite {
                timerDisplay
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
            }

            Divider()

            conditionsSection
                .padding(16)

            Divider()

            footer
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
        }
        .frame(width: 300)
    }

    // MARK: - Main Toggle

    private var mainToggle: some View {
        Button {
            manager.setEnabled(!manager.isEnabled)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: manager.isEnabled ? "cup.and.saucer.fill" : "cup.and.saucer")
                    .font(.title2)
                    .foregroundColor(manager.isEnabled ? .orange : .secondary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(manager.isEnabled ? "Caffeine активен" : "Caffeine выключен")
                        .font(.headline)
                    if manager.isEnabled {
                        Text(durationSubtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                Circle()
                    .fill(manager.isEnabled ? Color.green : Color.gray.opacity(0.3))
                    .frame(width: 12, height: 12)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(manager.isEnabled ? Color.orange.opacity(0.08) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(manager.isEnabled ? Color.orange.opacity(0.3) : Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var durationSubtitle: String {
        if manager.duration == .indefinite {
            return "Бесконечно"
        }
        return "Осталось: \(formatTime(manager.remainingSeconds))"
    }

    // MARK: - Duration

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ДЛИТЕЛЬНОСТЬ")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack(spacing: 6) {
                durationChip(.indefinite)
                durationChip(.fiveMinutes)
                durationChip(.tenMinutes)
                durationChip(.thirtyMinutes)
            }
            HStack(spacing: 6) {
                durationChip(.oneHour)
                durationChip(.twoHours)
                Spacer()
            }
        }
    }

    private func durationChip(_ dur: CaffeineDuration) -> some View {
        let selected = manager.duration == dur
        return Button {
            manager.duration = dur
        } label: {
            Text(dur.label)
                .font(.system(size: 12, weight: selected ? .semibold : .regular))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(selected ? Color.accentColor : Color.primary.opacity(0.06))
                )
                .foregroundColor(selected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Timer

    private var timerDisplay: some View {
        HStack {
            Image(systemName: "clock")
                .foregroundColor(.secondary)
                .font(.caption)
            Text(formatTime(manager.remainingSeconds))
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.secondary)
            Spacer()
        }
    }

    // MARK: - Conditions

    private var conditionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ПОВЕДЕНИЕ")
                .font(.caption)
                .foregroundColor(.secondary)

            Toggle("Не засыпать при закрытии крышки", isOn: $manager.preventLidSleep)
                .toggleStyle(.checkbox)
                .font(.system(size: 13))

            Divider()

            Text("АВТООТКЛЮЧЕНИЕ")
                .font(.caption)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Toggle("При питании от батареи", isOn: $manager.disableOnBattery)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 13))

                if manager.disableOnBattery {
                    batteryThresholdView
                        .padding(.leading, 20)

                    batteryInfoView
                        .padding(.leading, 20)
                }
            }
        }
    }

    private var batteryThresholdView: some View {
        HStack(spacing: 8) {
            Text("Заряд <")
                .font(.system(size: 12))
                .foregroundColor(.secondary)

            Slider(
                value: Binding(
                    get: { Double(manager.batteryThreshold) },
                    set: { manager.batteryThreshold = Int($0) }
                ),
                in: 5...50,
                step: 5
            )

            Text("\(manager.batteryThreshold)%")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .frame(width: 35, alignment: .trailing)
        }
    }

    private var batteryInfoView: some View {
        HStack(spacing: 4) {
            Image(systemName: manager.isOnBattery ? "battery.25" : "battery.100.bolt")
                .foregroundColor(manager.isOnBattery ? .orange : .green)
                .font(.caption)
            Text("\(manager.batteryLevel)% — \(manager.isOnBattery ? "батарея" : "зарядка")")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            Button {
                NSApp.activate(ignoringOtherApps: true)
                NSApp.orderFrontStandardAboutPanel(options: [
                    .applicationName: "Caffeine",
                    .applicationVersion: "1.0.0",
                ])
            } label: {
                Image(systemName: "info.circle")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.borderless)

            Spacer()

            Button("Выход") {
                manager.disable()
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.borderless)
            .foregroundColor(.secondary)
        }
    }

    // MARK: - Helpers

    private func formatTime(_ seconds: Double) -> String {
        let total = Int(seconds)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }
}
