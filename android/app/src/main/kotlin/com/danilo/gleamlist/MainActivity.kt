package com.danilo.gleamlist

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var ocrChannel: LocalOcrChannel? = null
    private var pdfChannel: PdfShareChannel? = null
    private var backupChannel: SettingsBackupChannel? = null
    private var repositoryChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ocrChannel = LocalOcrChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        pdfChannel = PdfShareChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        backupChannel = SettingsBackupChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        repositoryChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, "com.danilo.gleamlist/repository",
        ).apply {
            setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    startActivity(
                        Intent(Intent.ACTION_VIEW, Uri.parse("https://github.com/doctorloveapp/gleamlist"))
                            .addCategory(Intent.CATEGORY_BROWSABLE),
                    )
                    result.success(null)
                } catch (_: ActivityNotFoundException) {
                    result.error("repository_unavailable", null, null)
                } catch (_: SecurityException) {
                    result.error("repository_unavailable", null, null)
                }
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (backupChannel?.onActivityResult(requestCode, resultCode, data) != true) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        ocrChannel?.close()
        ocrChannel = null
        pdfChannel?.close()
        pdfChannel = null
        backupChannel?.close()
        backupChannel = null
        repositoryChannel?.setMethodCallHandler(null)
        repositoryChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
