import BackgroundTasks
import Flutter
import UIKit

/// Refills the rolling window when iOS grants background time. The system
/// decides if and when this runs, so nothing here is relied on for timing.
public final class BackgroundReplan {
    public static let taskIdentifier = "app.ascend.replan"

    /// Set by the app delegate so plugins also work in the headless engine.
    public static var registerPlugins: ((FlutterPluginRegistry) -> Void)?

    private static let handleKey = "ascend.callback"
    private static var engine: FlutterEngine?
    private static var completion: ((Bool) -> Void)?

    static var callbackHandle: Int64 {
        get { (UserDefaults.standard.object(forKey: handleKey) as? NSNumber)?.int64Value ?? 0 }
        set { UserDefaults.standard.set(NSNumber(value: newValue), forKey: handleKey) }
    }

    /// Must run before the app finishes launching.
    public static func registerTask() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: taskIdentifier, using: .main) { task in
            scheduleNext()
            task.expirationHandler = { DispatchQueue.main.async { finished(false) } }
            run { task.setTaskCompleted(success: $0) }
        }
    }

    static func scheduleNext() {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 6 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }

    private static func run(_ done: @escaping (Bool) -> Void) {
        guard engine == nil, callbackHandle != 0,
            let callback = FlutterCallbackCache.lookupCallbackInformation(callbackHandle)
        else { return done(false) }
        completion = done
        let headless = FlutterEngine(name: "ascend.replan", project: nil, allowHeadlessExecution: true)
        engine = headless
        headless.run(withEntrypoint: callback.callbackName, libraryURI: callback.callbackLibraryPath)
        registerPlugins?(headless)
    }

    static func finished(_ success: Bool) {
        completion?(success)
        completion = nil
        let headless = engine
        engine = nil
        // Let the reply to Dart go out before the engine is destroyed.
        DispatchQueue.main.async { headless?.destroyContext() }
    }
}
