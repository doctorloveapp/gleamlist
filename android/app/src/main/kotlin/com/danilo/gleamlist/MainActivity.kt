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
    private val stableReleaseTag = Regex("(GleamlistVer|v)?[0-9]+\\.[0-9]+\\.[0-9]+", RegexOption.IGNORE_CASE)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ocrChannel = LocalOcrChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        pdfChannel = PdfShareChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        backupChannel = SettingsBackupChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        repositoryChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, "com.danilo.gleamlist/repository",
        ).apply {
            setMethodCallHandler { call, result ->
                val uri = when (call.method) {
                    "installedVersion" -> {
                        @Suppress("DEPRECATION")
                        val version = packageManager.getPackageInfo(packageName, 0).versionName
                        result.success(version)
                        return@setMethodCallHandler
                    }
                    "open" -> Uri.parse("https://github.com/doctorloveapp/gleamlist")
                    "openRelease" -> {
                        val link = (call.arguments as? String)?.let(Uri::parse)
                        if (link == null || !isReleasePage(link)) {
                            result.error("invalid_release_page", null, null)
                            return@setMethodCallHandler
                        }
                        link
                    }
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                try {
                    startActivity(
                        Intent(Intent.ACTION_VIEW, uri)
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

    private fun isReleasePage(uri: Uri): Boolean {
        val segments = uri.pathSegments
        return uri.scheme == "https" && uri.encodedAuthority == "github.com" &&
            uri.encodedQuery == null && uri.encodedFragment == null &&
            segments.size == 5 && segments[0] == "doctorloveapp" &&
            segments[1] == "gleamlist" && segments[2] == "releases" &&
            segments[3] == "tag" && stableReleaseTag.matches(segments[4])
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
