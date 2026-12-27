package ani.aayush262.dartotsu.channels

import android.app.Activity
import android.content.res.Configuration
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

fun Activity.registerTvMode(messenger: BinaryMessenger) {
    MethodChannel(messenger, "dartotsu/tv")
        .setMethodCallHandler { call, result ->
            if (call.method != "isTv") return@setMethodCallHandler result.notImplemented()
            val mode = resources.configuration.uiMode and Configuration.UI_MODE_TYPE_MASK
            result.success(mode == Configuration.UI_MODE_TYPE_TELEVISION)
        }
}
