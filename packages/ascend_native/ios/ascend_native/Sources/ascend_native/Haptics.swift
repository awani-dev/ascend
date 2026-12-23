import CoreHaptics
import UIKit

/// Short pulses for counting. iOS itself leaves them out when haptics are off
/// in the system settings.
final class Haptics {
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private var second: DispatchWorkItem?

    static var supported: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    /// `strength` is 1 to 100.
    func play(_ pulse: NativePulse, strength: Int64) {
        let share = CGFloat(min(max(strength, 1), 100)) / 100
        second?.cancel()
        second = nil
        switch pulse {
        case .count:
            light.impactOccurred(intensity: share)
            light.prepare()
        case .change:
            light.impactOccurred(intensity: share * 0.6)
        case .milestone:
            heavy.impactOccurred(intensity: share)
        case .complete:
            heavy.impactOccurred(intensity: share)
            let again = DispatchWorkItem { [weak self] in
                self?.heavy.impactOccurred(intensity: share)
            }
            second = again
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.13, execute: again)
        }
    }
}
