package com.jaylircy.app.audio

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.StatFs
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * MethodChannel `jaylircy/device_info` -> info perangkat (model, RAM, storage).
 *
 * Dipakai oleh PerformanceConfig (Fase 13) dan debug Profile.
 */
class DeviceInfoHandler(
    private val context: Context,
    binaryMessenger: BinaryMessenger,
) {
    private val channel = MethodChannel(binaryMessenger, "jaylircy/device_info")

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getDeviceInfo" -> result.success(collectInfo())
                else -> result.notImplemented()
            }
        }
    }

    private fun storageStats(): Pair<Long, Long> {
        val paths = listOf(
            Environment.getExternalStorageDirectory()?.path,
            Environment.getDataDirectory().path,
        ).filter { !it.isNullOrEmpty() }
        var bestTotal = 0L
        var bestFree = 0L
        for (path in paths) {
            val stat = StatFs(path)
            val total = stat.totalBytes
            val free = stat.availableBytes
            if (total > bestTotal) {
                bestTotal = total
                bestFree = free
            }
        }
        return bestTotal to bestFree
    }

    private fun collectInfo(): Map<String, Any> {
        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(memInfo)
        val ramMb = (memInfo.totalMem / (1024 * 1024)).toInt()

        val (totalBytes, freeBytes) = storageStats()
        val totalMb = (totalBytes / (1024 * 1024)).toInt()
        val freeMb = (freeBytes / (1024 * 1024)).toInt()

        return mapOf(
            "model" to Build.MODEL,
            "manufacturer" to Build.MANUFACTURER,
            "androidVersion" to Build.VERSION.RELEASE,
            "sdkInt" to Build.VERSION.SDK_INT,
            "ramMb" to ramMb,
            "storageTotalMb" to totalMb,
            "storageFreeMb" to freeMb,
        )
    }
}