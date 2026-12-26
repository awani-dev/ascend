import Foundation

/// Runs one job after another. Two plans that were scheduled at the same time
/// would both leave their alarms, and the user would hear them twice.
final class OneByOne {
    @MainActor private var last: Task<Void, Never>?

    func run(_ job: @escaping () async -> Void) {
        Task { @MainActor in
            let before = last
            last = Task {
                await before?.value
                await job()
            }
        }
    }
}
