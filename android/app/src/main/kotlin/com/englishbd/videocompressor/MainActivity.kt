package com.englishbd.videocompressor

import android.content.pm.ApplicationInfo
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun getInitialRoute(): String? {
        val debug = applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0
        return if (debug) intent.getStringExtra("preview_route") ?: super.getInitialRoute()
        else super.getInitialRoute()
    }
}
