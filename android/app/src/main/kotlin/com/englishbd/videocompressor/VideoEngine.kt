package com.englishbd.videocompressor

import android.content.Context
import android.media.MediaMetadataRetriever
import android.media.MediaCodecInfo
import android.media.MediaCodecList
import android.net.Uri
import android.graphics.Bitmap
import android.os.Build
import java.io.ByteArrayOutputStream
import org.json.JSONObject
import android.provider.OpenableColumns
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.Presentation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.DefaultEncoderFactory
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.ProgressHolder
import androidx.media3.transformer.Transformer
import androidx.media3.transformer.VideoEncoderSettings
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID

@UnstableApi
class VideoEngine(private val context: Context) {
    val exports = File(context.filesDir, "exports")
    private val progress = ProgressHolder()
    private val history = context.getSharedPreferences("video_history", Context.MODE_PRIVATE)
    private var running: Job? = null

    private data class Job(
        val transformer: Transformer,
        val file: File,
        val reply: MethodChannel.Result,
    )

    fun readMetadata(uri: Uri): Map<String, Any>? {
        var name = "Video"
        var bytes = 0L
        context.contentResolver.query(
            uri, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                name = cursor.getString(0) ?: name
                bytes = cursor.getLong(1).coerceAtLeast(0L)
            }
        }
        val media = MediaMetadataRetriever()
        return try {
            media.setDataSource(context, uri)
            val duration = media.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: return null
            val width = media.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)
                ?.toIntOrNull() ?: return null
            val height = media.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)
                ?.toIntOrNull() ?: return null
            if (duration <= 0 || width <= 0 || height <= 0) return null
            if (bytes == 0L) {
                bytes = context.contentResolver.openAssetFileDescriptor(uri, "r")
                    ?.use { it.length.coerceAtLeast(0L) } ?: 0L
            }
            val metadata = mutableMapOf<String, Any>(
                "uri" to uri.toString(), "name" to name, "bytes" to bytes,
                "durationMs" to duration, "width" to width, "height" to height,
                "hasAudio" to (media.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO) == "yes"),
            )
            if (Build.VERSION.SDK_INT >= 27) {
                val thumb = runCatching {
                    media.getScaledFrameAtTime(0, MediaMetadataRetriever.OPTION_CLOSEST_SYNC, 256, 144)
                }.getOrNull()
                if (thumb != null) {
                    try {
                        val buffer = ByteArrayOutputStream()
                        if (thumb.compress(Bitmap.CompressFormat.JPEG, 80, buffer)) {
                            metadata["thumbnail"] = buffer.toByteArray()
                        }
                    } finally {
                        thumb.recycle()
                    }
                }
            }
            metadata
        } finally {
            media.release()
        }
    }

    fun start(options: Map<*, *>, reply: MethodChannel.Result) {
        if (running != null) {
            reply.error("busy", "A video is already processing.", null)
            return
        }
        val uri = Uri.parse(options["uri"] as? String ?: "")
        val height = (options["height"] as? Number)?.toInt()
        val bitrate = (options["bitrate"] as? Number)?.toInt()
        val start = (options["startMs"] as? Number)?.toLong() ?: 0L
        val end = (options["endMs"] as? Number)?.toLong()
        val fps = (options["fps"] as? Number)?.toInt()
        if (uri.scheme != "content" || height !in setOf(480, 720, 1080) ||
            bitrate == null || bitrate !in 100_000..30_000_000 ||
            start < 0 || (end != null && end <= start) ||
            (fps != null && fps !in setOf(24, 30))
        ) {
            reply.error("invalid", "Check the selected video and output settings.", null)
            return
        }

        val file = File(exports, "${UUID.randomUUID()}.mp4")
        try {
            check(exports.isDirectory || exports.mkdirs())
            val clipping = MediaItem.ClippingConfiguration.Builder().setStartPositionMs(start)
            if (end != null) clipping.setEndPositionMs(end)
            val input = MediaItem.Builder().setUri(uri).setClippingConfiguration(clipping.build()).build()
            val edited = EditedMediaItem.Builder(input)
                .setRemoveAudio(options["keepAudio"] == false)
                .setEffects(Effects(emptyList(), listOf(Presentation.createForHeight(height!!))))
            if (fps != null) edited.setFrameRate(fps)
            val mime = if (options["hevc"] == true) MimeTypes.VIDEO_H265 else MimeTypes.VIDEO_H264
            val encoderSettings = VideoEncoderSettings.Builder().setBitrate(bitrate)
            if (options["sizePriority"] == true && supportsCbr(mime)) {
                encoderSettings.setBitrateMode(MediaCodecInfo.EncoderCapabilities.BITRATE_MODE_CBR)
            }
            val encoder = DefaultEncoderFactory.Builder(context)
                .setRequestedVideoEncoderSettings(encoderSettings.build())
                .build()
            val transformer = Transformer.Builder(context)
                .setEncoderFactory(encoder)
                .setVideoMimeType(mime)
                .setAudioMimeType(MimeTypes.AUDIO_AAC)
                .addListener(object : Transformer.Listener {
                    override fun onCompleted(composition: Composition, result: ExportResult) {
                        val job = running?.takeIf { it.file == file } ?: return
                        running = null
                        if (file.length() <= 0L) {
                            file.delete()
                            job.reply.error("empty", "The encoder produced an empty file.", null)
                            return
                        }
                        recordExport(file, options)
                        job.reply.success(mapOf("id" to file.name, "bytes" to file.length()))
                    }

                    override fun onError(composition: Composition, result: ExportResult, error: ExportException) {
                        val job = running?.takeIf { it.file == file } ?: return
                        running = null
                        file.delete()
                        job.reply.error("encode", "This video or output format could not be processed.", null)
                    }
                }).build()
            running = Job(transformer, file, reply)
            transformer.start(edited.build(), file.absolutePath)
        } catch (_: Exception) {
            running = null
            file.delete()
            reply.error("encode", "The encoder could not start. Check the video and free space.", null)
        }
    }

    private fun supportsCbr(mime: String): Boolean {
        val candidates = MediaCodecList(MediaCodecList.REGULAR_CODECS).codecInfos.filter {
            it.isEncoder && it.supportedTypes.contains(mime)
        }
        return candidates.isNotEmpty() && candidates.all {
            it.getCapabilitiesForType(mime).encoderCapabilities.isBitrateModeSupported(
                MediaCodecInfo.EncoderCapabilities.BITRATE_MODE_CBR
            )
        }
    }

    fun progress(): Int? {
        val job = running ?: return null
        return if (job.transformer.getProgress(progress) == Transformer.PROGRESS_STATE_AVAILABLE) {
            progress.progress
        } else null
    }

    fun cancel() {
        val job = running ?: return
        running = null
        job.transformer.cancel()
        job.file.delete()
        job.reply.error("cancelled", "Compression cancelled.", null)
    }

    private fun recordExport(file: File, options: Map<*, *>) {
        val entry = JSONObject().apply {
            put("name", options["name"] as? String ?: "Video")
            put("inputBytes", (options["inputBytes"] as? Number)?.toLong() ?: 0L)
            put("durationMs", (options["durationMs"] as? Number)?.toLong() ?: 0L)
            put("width", (options["width"] as? Number)?.toInt() ?: 0)
            put("height", (options["sourceHeight"] as? Number)?.toInt() ?: 0)
            put("createdAt", System.currentTimeMillis())
        }
        history.edit().putString(file.name, entry.toString()).apply()
    }

    fun listHistory(): List<Map<String, Any>> =
        history.all.mapNotNull { (id, value) ->
            val file = output(id) ?: return@mapNotNull null
            val entry = runCatching { JSONObject(value as String) }.getOrNull()
                ?: return@mapNotNull null
            mapOf(
                "id" to id, "bytes" to file.length(),
                "name" to entry.optString("name", "Video"),
                "inputBytes" to entry.optLong("inputBytes"),
                "durationMs" to entry.optLong("durationMs"),
                "width" to entry.optInt("width"), "height" to entry.optInt("height"),
                "createdAt" to entry.optLong("createdAt"),
            )
        }.sortedByDescending { it["createdAt"] as Long }

    fun deleteExport(id: String?): Boolean {
        val file = output(id) ?: return false
        if (!file.delete()) return false
        history.edit().remove(file.name).apply()
        return true
    }

    fun output(id: String?): File? =
        id?.takeIf { it.matches(Regex("[0-9a-f-]{36}\\.mp4")) }
            ?.let { File(exports, it) }
            ?.takeIf { it.isFile }
}
