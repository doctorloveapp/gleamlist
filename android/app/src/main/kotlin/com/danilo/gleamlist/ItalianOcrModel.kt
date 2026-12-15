package com.danilo.gleamlist

import android.content.Context
import android.util.AtomicFile
import java.io.File
import java.io.InputStream
import java.security.DigestInputStream
import java.security.MessageDigest

internal class ItalianOcrModel(private val context: Context) {
    fun prepare(): File {
        val root = File(context.noBackupFilesDir, "tesseract")
        val directory = File(root, "tessdata")
        check(directory.isDirectory || directory.mkdirs())
        val model = AtomicFile(File(directory, "ita.traineddata"))
        if (model.baseFile.isFile && model.openRead().use { digest(it) } == SHA256) {
            return root
        }

        val output = model.startWrite()
        try {
            val checksum = context.assets.open("tessdata/ita.traineddata").use { input ->
                digest(input) { it.copyTo(output) }
            }
            check(checksum == SHA256)
            model.finishWrite(output)
        } catch (error: Exception) {
            model.failWrite(output)
            throw error
        }
        return root
    }

    private fun digest(input: InputStream, read: ((InputStream) -> Unit)? = null): String {
        val algorithm = MessageDigest.getInstance("SHA-256")
        val stream = DigestInputStream(input, algorithm)
        if (read == null) {
            val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
            while (stream.read(buffer) != -1) { /* Feed the digest from the existing file. */ }
        } else {
            read(stream)
        }
        return algorithm.digest().joinToString("") { "%02x".format(it) }
    }

    private companion object {
        const val SHA256 = "b8f89e1e785118dac4d51ae042c029a64edb5c3ee42ef73027a6d412748d8827"
    }
}
