package com.englishbd.videocompressor

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.net.Uri
import androidx.core.content.FileProvider
import androidx.media3.common.util.UnstableApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

@UnstableApi
class MainActivity : FlutterActivity() {
    private val video by lazy { VideoEngine(applicationContext) }
    private var picker: MethodChannel.Result? = null
    private var pendingSave: Pair<File, MethodChannel.Result>? = null

    override fun getInitialRoute(): String? {
        val debug = applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0
        return if (debug) intent.getStringExtra("preview_route") ?: super.getInitialRoute()
        else super.getInitialRoute()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "englishbd.video_compressor/media")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pick" -> pickVideos(result)
                    "encode" -> video.start(call.arguments as? Map<*, *> ?: emptyMap<String, Any>(), result)
                    "history" -> result.success(video.listHistory())
                    "delete" -> result.success(video.deleteExport(call.argument("id")))
                    "play" -> playVideo(call.argument("id"), call.argument("uri"), result)
                    "progress" -> result.success(video.progress())
                    "cancel" -> {
                        video.cancel()
                        result.success(null)
                    }
                    "save" -> saveVideo(call.argument("id"), call.argument("name"), result)
                    "share" -> shareVideo(call.argument("id"), result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun pickVideos(result: MethodChannel.Result) {
        if (picker != null) {
            result.error("busy", "The video picker is already open.", null)
            return
        }
        picker = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("video/*")
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        try {
            startActivityForResult(intent, 4301)
        } catch (_: ActivityNotFoundException) {
            picker = null
            result.error("picker", "Android could not open a video picker.", null)
        }
    }

    private fun saveVideo(id: String?, name: String?, result: MethodChannel.Result) {
        val file = video.output(id)
        if (file == null || pendingSave != null) {
            result.error("save", "This export cannot be saved right now.", null)
            return
        }
        pendingSave = file to result
        val suggested = (name ?: "compressed.mp4").replace(Regex("[/\\\\]"), "-")
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
            .setType("video/mp4").putExtra(Intent.EXTRA_TITLE, suggested)
        try {
            startActivityForResult(intent, 4302)
        } catch (_: ActivityNotFoundException) {
            pendingSave = null
            result.error("save", "Android could not open a save location.", null)
        }
    }

    private fun playVideo(id: String?, rawUri: String?, result: MethodChannel.Result) {
        val file = video.output(id)
        val uri = if (file != null) {
            FileProvider.getUriForFile(this, "$packageName.exports", file)
        } else {
            rawUri?.let(Uri::parse)?.takeIf { it.scheme == "content" }
        }
        if (uri == null) {
            result.error("play", "This video is unavailable.", null)
            return
        }
        try {
            startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, "video/*")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error("play", "No video player is available on this device.", null)
        } catch (_: SecurityException) {
            result.error("play", "Android no longer grants access to this video.", null)
        }
    }

    private fun shareVideo(id: String?, result: MethodChannel.Result) {
        val file = video.output(id)
        if (file == null) {
            result.error("share", "This export is no longer available.", null)
            return
        }
        val uri = FileProvider.getUriForFile(this, "$packageName.exports", file)
        val intent = Intent(Intent.ACTION_SEND).setType("video/mp4")
            .putExtra(Intent.EXTRA_STREAM, uri)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        intent.clipData = ClipData.newRawUri("Compressed video", uri)
        try {
            startActivity(Intent.createChooser(intent, null))
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error("share", "Android could not open the share sheet.", null)
        }
    }

    @Deprecated("FlutterActivity still dispatches document picker activity results here.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        when (requestCode) {
            4301 -> {
                val result = picker ?: return
                picker = null
                if (resultCode != Activity.RESULT_OK || data == null) {
                    result.success(emptyList<Any>())
                    return
                }
                val uris = linkedSetOf<Uri>()
                data.data?.let(uris::add)
                data.clipData?.let { clips ->
                    for (index in 0 until minOf(clips.itemCount, 16)) {
                        clips.getItemAt(index).uri?.let(uris::add)
                    }
                }
                Thread {
                    val selected = uris.filter { it.scheme == "content" }.mapNotNull { uri ->
                        runCatching { video.readMetadata(uri) }.getOrNull()
                    }
                    runOnUiThread {
                        if (selected.isEmpty()) {
                            result.error("metadata", "Android could not read the selected video.", null)
                        } else result.success(selected)
                    }
                }.start()
            }
            4302 -> {
                val (file, result) = pendingSave ?: return
                pendingSave = null
                val uri = data?.data
                if (resultCode != Activity.RESULT_OK || uri == null) {
                    result.success(false)
                    return
                }
                Thread {
                    val copied = runCatching {
                        val output = contentResolver.openOutputStream(uri, "w") ?: error("No output")
                        output.use { target -> file.inputStream().use { it.copyTo(target) } }
                    }.isSuccess
                    runOnUiThread {
                        if (copied) result.success(true)
                        else result.error("save", "The compressed video could not be saved.", null)
                    }
                }.start()
            }
        }
    }

    override fun onDestroy() {
        video.cancel()
        super.onDestroy()
    }
}
