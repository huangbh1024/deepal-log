package com.deepal.log

import android.app.Activity
import android.appwidget.AppWidgetHost
import android.appwidget.AppWidgetHostView
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Process
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.ProgressBar
import android.widget.TextView
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * AppWidgetHost 桥：由本 App 自己绑定深蓝官方小组件（不需要把小组件加到桌面），
 * 再把它的 View 树拍平成节点列表。
 *
 * 和 pocket-car-control 的 brand pack 一样：普通 App 拿不到 BIND_APPWIDGET，首次绑定
 * 要经系统授权页 `ACTION_APPWIDGET_BIND` 点一次「允许」，之后系统按包记住授权，
 * `AppWidgetHost` 就能自己挂一个 `AppWidgetHostView` 收官方 App 推的 RemoteViews。
 *
 * 原生侧只负责「拿到 View、读文本/进度、点一下刷新控件」；
 * 「哪个 View id 是电量、哪个是续航」由 Dart 按服务端下发的适配包解释。
 */
class WidgetHostBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {

    private val manager: AppWidgetManager = AppWidgetManager.getInstance(activity)
    private val host = AppWidgetHost(activity, HOST_ID)

    /** widgetId → 挂到窗口上的宿主 View（RemoteViews 只有 apply 过才有内容）。 */
    private val hostViews = mutableMapOf<Int, AppWidgetHostView>()

    private class PendingBind(val result: MethodChannel.Result, val widgetId: Int)

    private var pendingBind: PendingBind? = null

    init {
        // AppWidgetHost 要先 startListening 才能 createView。
        host.startListening()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "listProviders" -> result.success(listProviders(call.argument<String>("packageName")))
                "boundWidgets" -> result.success(boundWidgets())
                "bind" -> bind(
                    call.argument<String>("packageName"),
                    call.argument<String>("provider"),
                    result,
                )
                "snapshot" -> result.success(snapshot(call.argument<Int>("widgetId")))
                "click" -> result.success(click(call.argument<Int>("widgetId"), call.argument<String>("viewId")))
                else -> result.notImplemented()
            }
        } catch (error: Throwable) {
            result.error("widget_host_error", error.message ?: error.javaClass.simpleName, null)
        }
    }

    /** 系统弹窗确认绑定后的回调；返回 true 表示这个 requestCode 归本桥处理。 */
    fun onActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != REQUEST_BIND) {
            return false
        }
        val pending = pendingBind ?: return false
        pendingBind = null
        if (resultCode != Activity.RESULT_OK) {
            host.deleteAppWidgetId(pending.widgetId)
            pending.result.error("bind_denied", "没有获得绑定小组件的授权", null)
            return true
        }
        finishBind(pending.widgetId, pending.result)
        return true
    }

    fun dispose() {
        pendingBind?.result?.error("disposed", "页面已关闭", null)
        pendingBind = null
        hostViews.clear()
        host.stopListening()
    }

    private fun listProviders(packageName: String?): List<Map<String, Any?>> {
        if (packageName.isNullOrEmpty()) {
            return emptyList()
        }
        val packageManager = activity.packageManager
        return installedProviders(packageName).map { info ->
            mapOf(
                "className" to info.provider.className,
                "label" to (info.loadLabel(packageManager) ?: ""),
                "minWidth" to info.minWidth,
                "minHeight" to info.minHeight,
            )
        }
    }

    /** 指定包名下系统已安装的小组件。Android 11+ 要在 manifest 的 `<queries>` 里声明该包才枚举得到。 */
    private fun installedProviders(packageName: String): List<AppWidgetProviderInfo> = try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            manager.getInstalledProvidersForPackage(packageName, Process.myUserHandle()) ?: emptyList()
        } else {
            manager.installedProviders.filter { it.provider.packageName == packageName }
        }
    } catch (error: RuntimeException) {
        emptyList()
    }

    private fun findProvider(component: ComponentName): AppWidgetProviderInfo? =
        installedProviders(component.packageName).firstOrNull { it.provider == component }
            ?: manager.installedProviders.firstOrNull { it.provider == component }

    private fun boundWidgets(): List<Map<String, Any?>> {
        val ids = host.appWidgetIds ?: IntArray(0)
        val out = ArrayList<Map<String, Any?>>(ids.size)
        for (id in ids) {
            val info = manager.getAppWidgetInfo(id) ?: continue
            out.add(boundInfo(id, info))
        }
        return out
    }

    private fun bind(packageName: String?, providerClass: String?, result: MethodChannel.Result) {
        if (packageName.isNullOrEmpty() || providerClass.isNullOrEmpty()) {
            result.error("invalid_args", "缺少 packageName / provider", null)
            return
        }
        boundWidgets().firstOrNull {
            it["packageName"] == packageName && it["provider"] == providerClass
        }?.let {
            result.success(it)
            return
        }

        val component = ComponentName(packageName, providerClass)
        val info = findProvider(component)
        val widgetId = host.allocateAppWidgetId()
        val options = widgetOptions()
        if (manager.bindAppWidgetIdIfAllowed(widgetId, component, options)) {
            finishBind(widgetId, result)
            return
        }
        if (info == null) {
            host.deleteAppWidgetId(widgetId)
            result.error(
                "provider_not_found",
                "没有找到小组件 $providerClass（深蓝 App 未安装，或系统不允许本应用枚举它的小组件）",
                null,
            )
            return
        }

        pendingBind = PendingBind(result, widgetId)
        val intent = Intent(AppWidgetManager.ACTION_APPWIDGET_BIND).apply {
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_PROVIDER, component)
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_OPTIONS, options)
        }
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST_BIND)
        } catch (error: RuntimeException) {
            pendingBind = null
            host.deleteAppWidgetId(widgetId)
            result.error("bind_unavailable", "系统不允许绑定小组件：${error.message}", null)
        }
    }

    /** 绑定完成（免授权或系统授权页点过允许）后：建宿主 View、把当前 RemoteViews 拉下来。 */
    private fun finishBind(widgetId: Int, result: MethodChannel.Result) {
        val info = manager.getAppWidgetInfo(widgetId)
        if (info == null) {
            host.deleteAppWidgetId(widgetId)
            result.error("bind_failed", "系统没有完成小组件绑定", null)
            return
        }
        try {
            manager.updateAppWidgetOptions(widgetId, widgetOptions())
        } catch (error: RuntimeException) {
            // provider 正在重启时系统可能拒绝更新 options，绑定本身已经生效，忽略即可。
        }
        ensureHostView(widgetId, info)
        result.success(boundInfo(widgetId, info))
    }

    private fun snapshot(widgetId: Int?): Map<String, Any?> {
        val id = widgetId ?: throw IllegalArgumentException("缺少 widgetId")
        val info = manager.getAppWidgetInfo(id) ?: throw IllegalStateException("小组件 $id 没有绑定")
        val root = ensureHostView(id, info)
        val nodes = ArrayList<Map<String, Any?>>(128)
        collectNodes(root, parentVisible = true, out = nodes)
        return mapOf(
            "widgetId" to id,
            "provider" to info.provider.className,
            "packageName" to info.provider.packageName,
            "nodes" to nodes,
        )
    }

    private fun click(widgetId: Int?, viewId: String?): Boolean {
        val id = widgetId ?: return false
        if (viewId.isNullOrEmpty()) {
            return false
        }
        val info = manager.getAppWidgetInfo(id) ?: return false
        val root = ensureHostView(id, info)
        val target = findViewId(root, viewId) ?: return false
        return target.performClick()
    }

    private fun ensureHostView(widgetId: Int, info: AppWidgetProviderInfo): AppWidgetHostView {
        hostViews[widgetId]?.let { return it }
        val view = host.createView(activity, widgetId, info)
        view.setPadding(0, 0, 0, 0)
        val parent = activity.findViewById<ViewGroup>(android.R.id.content)
        if (parent != null) {
            parent.addView(view, FrameLayout.LayoutParams(1, 1))
            view.alpha = 0f
        }
        hostViews[widgetId] = view
        // createView 只是把宿主 View 登记进 AppWidgetHost；系统缓存的 RemoteViews 要等这次
        // startListening 才会投递到它上面（顺序颠倒的话第一次推送会丢，View 一直是空的）。
        host.startListening()
        return view
    }

    private fun collectNodes(view: View, parentVisible: Boolean, out: MutableList<Map<String, Any?>>) {
        val visible = parentVisible && view.visibility == View.VISIBLE
        val node = HashMap<String, Any?>(6)
        node["id"] = resourceEntryName(view)
        node["type"] = view.javaClass.simpleName
        node["visible"] = visible
        if (view is TextView) {
            node["text"] = view.text?.toString() ?: ""
        }
        if (view is ProgressBar) {
            node["progress"] = view.progress
            node["max"] = view.max
        }
        out.add(node)
        if (view is ViewGroup) {
            for (index in 0 until view.childCount) {
                collectNodes(view.getChildAt(index), visible, out)
            }
        }
    }

    private fun findViewId(view: View, viewId: String): View? {
        if (resourceEntryName(view) == viewId) {
            return view
        }
        if (view is ViewGroup) {
            for (index in 0 until view.childCount) {
                val hit = findViewId(view.getChildAt(index), viewId)
                if (hit != null) {
                    return hit
                }
            }
        }
        return null
    }

    private fun resourceEntryName(view: View): String {
        val id = view.id
        if (id == View.NO_ID) {
            return ""
        }
        return try {
            view.resources.getResourceEntryName(id)
        } catch (error: RuntimeException) {
            ""
        }
    }

    private fun boundInfo(widgetId: Int, info: AppWidgetProviderInfo): Map<String, Any?> = mapOf(
        "widgetId" to widgetId,
        "provider" to info.provider.className,
        "packageName" to info.provider.packageName,
        "label" to (info.loadLabel(activity.packageManager) ?: ""),
    )

    private fun widgetOptions(): Bundle {
        val screenWidthDp = activity.resources.configuration.screenWidthDp
        val width = if (screenWidthDp > 0) {
            val padding = ((screenWidthDp - 330) / 2).coerceIn(4, 20)
            (screenWidthDp - 2 * padding).coerceAtLeast(1)
        } else {
            DEFAULT_WIDTH_DP
        }
        return Bundle().apply {
            putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, width)
            putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, width)
            putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, WIDGET_HEIGHT_DP)
            putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, WIDGET_HEIGHT_DP)
            putInt(
                AppWidgetManager.OPTION_APPWIDGET_HOST_CATEGORY,
                AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN,
            )
        }
    }

    companion object {
        const val CHANNEL = "com.deepal.log/widget_host"
        private const val HOST_ID = 0x7072
        private const val REQUEST_BIND = 0x7073
        private const val WIDGET_HEIGHT_DP = 140
        private const val DEFAULT_WIDTH_DP = 320
    }
}
