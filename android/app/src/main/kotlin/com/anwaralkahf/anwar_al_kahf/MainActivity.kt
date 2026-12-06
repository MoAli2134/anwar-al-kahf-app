package com.anwaralkahf.anwar_al_kahf

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "anwar_al_kahf/icon"
        ).setMethodCallHandler { call, result ->
            if (call.method == "setIcon") {
                val variant = call.argument<String>("variant") ?: "default"
                setIconVariant(variant)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    // Enables one launcher component (the main activity or one alias) and
    // disables the others, so the home-screen icon changes without
    // reinstalling. DONT_KILL_APP keeps the running app alive.
    private fun setIconVariant(variant: String) {
        val pm = packageManager
        val components = mapOf(
            "default" to ComponentName(this, "com.anwaralkahf.anwar_al_kahf.MainActivity"),
            "cream" to ComponentName(this, "com.anwaralkahf.anwar_al_kahf.MainActivityAliasCream"),
            "gold" to ComponentName(this, "com.anwaralkahf.anwar_al_kahf.MainActivityAliasGold")
        )
        for ((key, cn) in components) {
            pm.setComponentEnabledSetting(
                cn,
                if (key == variant) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP
            )
        }
    }
}
