package app.ascend.bridge

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.concurrent.futures.CallbackToFutureAdapter
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.ListenableWorker
import androidx.work.OneTimeWorkRequest
import androidx.work.PeriodicWorkRequest
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.google.common.util.concurrent.ListenableFuture
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.view.FlutterCallbackInformation
import java.util.concurrent.TimeUnit

/**
 * Self-healing layer: runs the Dart planner in a headless engine to extend
 * the rolling window. It never delivers a notification itself, because
 * WorkManager gives no timing guarantee.
 */
class ReplanWorker(context: Context, parameters: WorkerParameters) :
    ListenableWorker(context, parameters) {
    private val main = Handler(Looper.getMainLooper())
    private var engine: FlutterEngine? = null
    private var completer: CallbackToFutureAdapter.Completer<Result>? = null

    override fun startWork(): ListenableFuture<Result> = CallbackToFutureAdapter.getFuture {
        completer = it
        main.post(::launch)
        "ascend-replan"
    }

    private fun launch() {
        val callback = PlanStore(applicationContext).callbackHandle
            .takeIf { it != 0L }
            ?.let { handle ->
                FlutterInjector.instance().flutterLoader().run {
                    startInitialization(applicationContext)
                    ensureInitializationComplete(applicationContext, null)
                }
                FlutterCallbackInformation.lookupCallbackInformation(handle)
            } ?: return complete(Result.success()) // The app has never been opened.
        running += this
        main.postDelayed({ complete(Result.retry()) }, TIMEOUT_MS)
        engine = FlutterEngine(applicationContext).also {
            it.dartExecutor.executeDartCallback(
                DartExecutor.DartCallback(
                    applicationContext.assets,
                    FlutterInjector.instance().flutterLoader().findAppBundlePath(),
                    callback,
                ),
            )
        }
    }

    private fun complete(result: Result) {
        main.removeCallbacksAndMessages(null)
        running -= this
        completer?.set(result)
        completer = null
        // Let the reply to Dart go out before the engine is destroyed.
        engine?.let { running -> Handler(Looper.getMainLooper()).post(running::destroy) }
        engine = null
    }

    override fun onStopped() {
        main.post { complete(Result.retry()) }
    }

    companion object {
        private const val TIMEOUT_MS = 60_000L
        /** The periodic one and the one after a restart may overlap. */
        private val running = mutableSetOf<ReplanWorker>()

        /** Ends the worker whose engine talks through [messenger]. */
        fun finished(messenger: BinaryMessenger, success: Boolean) {
            running.firstOrNull { it.engine?.dartExecutor === messenger }
                ?.complete(if (success) Result.success() else Result.retry())
        }

        fun schedulePeriodic(context: Context) {
            val request = PeriodicWorkRequest.Builder(ReplanWorker::class.java, 8, TimeUnit.HOURS)
                .setConstraints(Constraints.NONE)
                .build()
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                "ascend-replan",
                ExistingPeriodicWorkPolicy.KEEP,
                request,
            )
        }

        fun runSoon(context: Context) {
            WorkManager.getInstance(context).enqueueUniqueWork(
                "ascend-replan-now",
                ExistingWorkPolicy.REPLACE,
                OneTimeWorkRequest.from(ReplanWorker::class.java),
            )
        }
    }
}
