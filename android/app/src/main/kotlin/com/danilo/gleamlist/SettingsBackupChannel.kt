package com.danilo.gleamlist

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.util.concurrent.Executors

private const val OPEN_BACKUP = 24610
private const val SAVE_BACKUP = 24611
private const val BACKUP_LIMIT = 64 * 1024 * 1024

internal class SettingsBackupChannel(private val activity: Activity, messenger: BinaryMessenger) : AutoCloseable {
    private data class Pending(
        val request: Int,
        val result: MethodChannel.Result,
        val bytes: ByteArray? = null,
    )

    private class BackupTooLarge : IOException()

    private val worker = Executors.newSingleThreadExecutor()
    private val channel = MethodChannel(messenger, "com.danilo.gleamlist/settings_backup")
    private var pending: Pending? = null

    init {
        channel.setMethodCallHandler { call, result ->
            if (pending != null) {
                result.error("backup_busy", null, null)
                return@setMethodCallHandler
            }
            val intent: Intent
            val operation: Pending
            when (call.method) {
                "open" -> {
                    // Some document providers label JSON files as generic binary data.
                    intent = Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*")
                    operation = Pending(OPEN_BACKUP, result)
                }
                "save" -> {
                    val name = call.argument<String>("name")
                    val bytes = call.argument<ByteArray>("bytes")
                    if (name.isNullOrBlank() || !name.endsWith(".gleamlist.json") ||
                        bytes == null || bytes.isEmpty() || bytes.size > BACKUP_LIMIT
                    ) {
                        result.error("backup_invalid_output", null, null)
                        return@setMethodCallHandler
                    }
                    intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .setType("application/json")
                        .putExtra(Intent.EXTRA_TITLE, name)
                    operation = Pending(SAVE_BACKUP, result, bytes)
                }
                else -> {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
            }
            intent.addCategory(Intent.CATEGORY_OPENABLE)
            intent.putExtra(Intent.EXTRA_LOCAL_ONLY, true)
            pending = operation
            try {
                activity.startActivityForResult(intent, operation.request)
            } catch (_: Exception) {
                complete(operation, error = "backup_picker_failed")
            }
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != OPEN_BACKUP && requestCode != SAVE_BACKUP) return false
        val operation = pending ?: return true
        if (operation.request != requestCode) return true
        if (resultCode == Activity.RESULT_CANCELED) {
            complete(operation)
            return true
        }
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            complete(operation, error = "backup_picker_failed")
            return true
        }
        worker.execute {
            val bytes = operation.bytes
            try {
                val value = if (bytes == null) read(uri) else {
                    write(uri, bytes)
                    true
                }
                activity.runOnUiThread { complete(operation, value) }
            } catch (failure: Exception) {
                val error = if (failure is BackupTooLarge) "backup_too_large" else "backup_io_failed"
                activity.runOnUiThread { complete(operation, error = error) }
            }
        }
        return true
    }

    private fun read(uri: Uri): ByteArray {
        val resolver = activity.contentResolver
        return resolver.openInputStream(uri)?.use { input ->
            val bytes = ByteArrayOutputStream()
            val buffer = ByteArray(32 * 1024)
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                if (count > BACKUP_LIMIT - bytes.size()) throw BackupTooLarge()
                bytes.write(buffer, 0, count)
            }
            bytes.toByteArray()
        } ?: throw IOException("Missing backup stream")
    }

    private fun write(uri: Uri, bytes: ByteArray) {
        val resolver = activity.contentResolver
        try {
            resolver.openOutputStream(uri, "wt")?.use { it.write(bytes) }
                ?: throw IOException("Missing backup stream")
        } catch (failure: Exception) {
            // ACTION_CREATE_DOCUMENT grants access to the new document only.
            runCatching { DocumentsContract.deleteDocument(resolver, uri) }
            throw failure
        }
    }

    private fun complete(operation: Pending, value: Any? = null, error: String? = null) {
        if (pending !== operation) return
        pending = null
        if (error == null) operation.result.success(value)
        else operation.result.error(error, null, null)
    }

    override fun close() {
        channel.setMethodCallHandler(null)
        pending?.let { complete(it) }
        worker.shutdown()
    }
}
