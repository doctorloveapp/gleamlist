package com.danilo.gleamlist

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

internal class PdfShareChannel(private val activity: Activity, messenger: BinaryMessenger) : AutoCloseable {
    private val cache = File(activity.cacheDir, "shopping-pdf")
    private val worker = Executors.newSingleThreadExecutor()
    private val channel = MethodChannel(messenger, "com.danilo.gleamlist/pdf")
    private var closed = false

    init {
        worker.execute { removeExpiredCopies() }
        channel.setMethodCallHandler { call, result ->
            if (call.method != "share") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val name = call.argument<String>("name")
            val bytes = call.argument<ByteArray>("bytes")
            if (name.isNullOrBlank() || !name.endsWith(".pdf") ||
                name.any { it == '/' || it == '\\' || it.isISOControl() } ||
                bytes == null || bytes.isEmpty()
            ) {
                result.error("invalid_pdf", null, null)
                return@setMethodCallHandler
            }
            worker.execute {
                val folder = File(cache, UUID.randomUUID().toString())
                val file = File(folder, name)
                try {
                    if (!folder.mkdirs()) throw IOException("PDF cache")
                    file.writeBytes(bytes)
                    activity.runOnUiThread { openChooser(file, result) }
                } catch (_: Exception) {
                    file.delete()
                    folder.delete()
                    result.error("pdf_write_failed", null, null)
                }
            }
        }
    }

    private fun openChooser(file: File, result: MethodChannel.Result) {
        try {
            check(!closed && !activity.isFinishing && !activity.isDestroyed)
            val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.pdf", file)
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "application/pdf"
                putExtra(Intent.EXTRA_STREAM, uri)
                clipData = ClipData.newRawUri(file.name, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            activity.startActivity(Intent.createChooser(intent, null))
            result.success(null)
        } catch (_: Exception) {
            file.delete()
            file.parentFile?.delete()
            result.error("pdf_share_failed", null, null)
        }
    }

    private fun removeExpiredCopies() {
        val cutoff = System.currentTimeMillis() - TimeUnit.HOURS.toMillis(24)
        cache.listFiles()?.forEach { folder ->
            folder.listFiles()?.filter { it.isFile && it.lastModified() < cutoff }
                ?.forEach { it.delete() }
            if (folder.isDirectory && folder.lastModified() < cutoff) folder.delete()
        }
    }

    override fun close() {
        closed = true
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }
}
