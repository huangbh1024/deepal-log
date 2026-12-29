package com.deepal.log

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private var widgetHost: WidgetHostBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val bridge = WidgetHostBridge(this)
        widgetHost = bridge
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WidgetHostBridge.CHANNEL)
            .setMethodCallHandler(bridge)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (widgetHost?.onActivityResult(requestCode, resultCode) == true) {
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        widgetHost?.dispose()
        widgetHost = null
        super.onDestroy()
    }
}
