package com.adblocker.adblocker

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val SAFARI_CHANNEL = "com.adblocker.adblocker/safari"
    private val DNS_CHANNEL = "com.adblocker.adblocker/dns"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Mock Safari methods (iOS only, not available on Android)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SAFARI_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "enableContentBlocker", "disableContentBlocker", "reloadContentBlocker", "updateRules" -> {
                    // Safari is iOS-only, return error on Android
                    result.error("NOT_AVAILABLE", "Safari content blocking is iOS-only", null)
                }
                "isContentBlockerEnabled" -> {
                    result.success(false)
                }
                else -> result.notImplemented()
            }
        }

        // DNS methods (from my previous artifact)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DNS_CHANNEL).setMethodCallHandler { call, result ->
            // ... DNS methods here
        }
    }
}