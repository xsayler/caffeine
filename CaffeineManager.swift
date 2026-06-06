import IOKit.pwr_mgt
import IOKit.ps
import Combine
import Foundation

// MARK: - Duration Options

enum CaffeineDuration: Double, CaseIterable, Identifiable {
    case indefinite = 0
    case fiveMinutes = 300
    case tenMinutes = 600
    case thirtyMinutes = 1800
    case oneHour = 3600
    case twoHours = 7200

    var id: Double { rawValue }

    var label: String {
        switch self {
        case .indefinite: return "∞"
        case .fiveMinutes: return "5м"
        case .tenMinutes: return "10м"
        case .thirtyMinutes: return "30м"
        case .oneHour: return "1ч"
        case .twoHours: return "2ч"
        }
    }
}

// MARK: - Manager

class CaffeineManager: ObservableObject {
    @Published var isEnabled = false
    @Published var duration: CaffeineDuration = .indefinite {
        didSet {
            UserDefaults.standard.set(duration.rawValue, forKey: "caffeine.duration")
            if isEnabled { restartTimer() }
        }
    }
    @Published var remainingSeconds: Double = 0
    @Published var preventLidSleep = false {
        didSet {
            UserDefaults.standard.set(preventLidSleep, forKey: "caffeine.preventLidSleep")
            if isEnabled { reconfigure() }
        }
    }
    @Published var disableOnBattery = false {
        didSet {
            UserDefaults.standard.set(disableOnBattery, forKey: "caffeine.disableOnBattery")
            if isEnabled {
                if disableOnBattery { startBatteryMonitor() }
                else { stopBatteryMonitor() }
            }
        }
    }
    @Published var batteryThreshold = 20 {
        didSet { UserDefaults.standard.set(batteryThreshold, forKey: "caffeine.batteryThreshold") }
    }
    @Published var batteryLevel: Int = 100
    @Published var isOnBattery = false

    private var assertionID: IOPMAssertionID = 0
    private var assertionCreated = false
    private var enableTime: Date?
    private var countdownTimer: Timer?
    private var batteryCheckTimer: Timer?

    // MARK: - Init (restore settings)

    init() {
        if let saved = CaffeineDuration(rawValue: UserDefaults.standard.double(forKey: "caffeine.duration")),
           saved != .indefinite || UserDefaults.standard.object(forKey: "caffeine.duration") != nil {
            self.duration = saved
        }
        self.preventLidSleep = UserDefaults.standard.bool(forKey: "caffeine.preventLidSleep")
        self.disableOnBattery = UserDefaults.standard.bool(forKey: "caffeine.disableOnBattery")
        let t = UserDefaults.standard.integer(forKey: "caffeine.batteryThreshold")
        self.batteryThreshold = t > 0 ? t : 20

        updateBatteryState()
    }

    // MARK: - Public

    func setEnabled(_ on: Bool) {
        on ? enable() : disable()
    }

    func enable() {
        createAssertion()
        guard assertionCreated else { return }

        isEnabled = true
        enableTime = Date()

        if duration != .indefinite {
            remainingSeconds = duration.rawValue
            startCountdown()
        }
        if disableOnBattery {
            startBatteryMonitor()
        }
    }

    func disable() {
        releaseAssertion()
        isEnabled = false
        enableTime = nil
        remainingSeconds = 0
        stopCountdown()
        stopBatteryMonitor()
    }

    // MARK: - Assertion

    private func createAssertion() {
        let type = preventLidSleep
            ? "PreventSystemSleep"
            : "PreventUserIdleDisplaySleep"

        let result = IOPMAssertionCreateWithName(
            type as CFString,
            IOPMAssertionLevel(255),
            "Caffeine" as CFString,
            &assertionID
        )
        if result == kIOReturnSuccess {
            assertionCreated = true
        }
    }

    private func releaseAssertion() {
        if assertionCreated {
            IOPMAssertionRelease(assertionID)
            assertionCreated = false
        }
    }

    private func reconfigure() {
        guard isEnabled else { return }
        releaseAssertion()
        createAssertion()
        if !assertionCreated {
            isEnabled = false
        }
    }

    // MARK: - Countdown Timer

    private func restartTimer() {
        stopCountdown()
        enableTime = Date()

        if duration != .indefinite {
            remainingSeconds = duration.rawValue
            startCountdown()
        } else {
            remainingSeconds = 0
        }
    }

    private func startCountdown() {
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, self.isEnabled, let start = self.enableTime else { return }
            let elapsed = Date().timeIntervalSince(start)
            self.remainingSeconds = max(0, self.duration.rawValue - elapsed)
            if self.remainingSeconds <= 0 { self.disable() }
        }
    }

    private func stopCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    // MARK: - Battery Monitoring

    private func startBatteryMonitor() {
        updateBatteryState()
        batteryCheckTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            guard let self, self.isEnabled else { return }
            self.updateBatteryState()
            if self.isOnBattery && self.batteryLevel <= self.batteryThreshold {
                self.disable()
            }
        }
    }

    private func stopBatteryMonitor() {
        batteryCheckTimer?.invalidate()
        batteryCheckTimer = nil
    }

    private func updateBatteryState() {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return }

        for source in sources {
            if let desc = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
               (desc["Type"] as? String) == "InternalBattery" {
                isOnBattery = !(desc["Is Charging"] as? Bool ?? true)
                batteryLevel = desc["Current Capacity"] as? Int ?? 100
                return
            }
        }
    }

    deinit {
        releaseAssertion()
        stopCountdown()
        stopBatteryMonitor()
    }
}
