package com.danilo.gleamlist

import android.content.Context
import android.graphics.BitmapFactory
import android.graphics.BitmapRegionDecoder
import android.graphics.Rect
import com.googlecode.tesseract.android.TessBaseAPI
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

internal class LocalOcrChannel(context: Context, messenger: BinaryMessenger) : AutoCloseable {
    private val worker = Executors.newSingleThreadExecutor()
    private val model = ItalianOcrModel(context)
    private val channel = MethodChannel(messenger, "com.danilo.gleamlist/ocr")

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method !in listOf("recognizeItalian", "recognizeRegions")) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val regions = call.method == "recognizeRegions"
            val image = if (regions) call.argument<ByteArray>("image") else call.arguments as? ByteArray
            if (image == null || image.isEmpty()) {
                result.error("invalid_image", null, null)
                return@setMethodCallHandler
            }
            worker.execute {
                try {
                    result.success(if (regions) {
                        recognizeRegions(image, call.argument<List<List<Int>>>("regions").orEmpty(),
                            call.argument<Boolean>("singleLine") == true)
                    } else recognize(image))
                } catch (_: IllegalArgumentException) {
                    result.error("invalid_image", null, null)
                } catch (_: LinkageError) {
                    result.error("native_library_unavailable", null, null)
                } catch (_: Exception) {
                    result.error("ocr_failed", null, null)
                }
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun recognizeRegions(
        image: ByteArray, regions: List<List<Int>>, singleLine: Boolean,
    ): List<Map<String, Any>> {
        val decoder = requireNotNull(BitmapRegionDecoder.newInstance(image, 0, image.size, false))
        try {
            val tess = TessBaseAPI()
            try {
                check(tess.init(model.prepare().path, "ita", TessBaseAPI.OEM_LSTM_ONLY))
                tess.pageSegMode = if (singleLine) TessBaseAPI.PageSegMode.PSM_SINGLE_LINE
                    else TessBaseAPI.PageSegMode.PSM_SPARSE_TEXT
                return buildList {
                    for (coords in regions) {
                        require(coords.size == 4)
                        val (left, top, right, bottom) = coords
                        require(left >= 0 && top >= 0 && right <= decoder.width && bottom <= decoder.height)
                        require(right > left && bottom > top)
                        val bitmap = requireNotNull(
                            decoder.decodeRegion(Rect(left, top, right, bottom), BitmapFactory.Options()),
                        )
                        try {
                            tess.setImage(bitmap)
                            if (!tess.getUTF8Text().isNullOrBlank()) {
                                addAll(readLines(tess, left, top))
                            }
                            tess.clear()
                        } finally {
                            bitmap.recycle()
                        }
                    }
                }
            } finally {
                tess.recycle()
            }
        } finally {
            decoder.recycle()
        }
    }

    private fun recognize(image: ByteArray): Map<String, Any> {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(image, 0, image.size, bounds)
        require(bounds.outWidth > 0 && bounds.outHeight > 0)
        require(bounds.outWidth.toLong() * bounds.outHeight <= 16_000_000L)
        val bitmap = requireNotNull(BitmapFactory.decodeByteArray(image, 0, image.size))
        try {
            val tess = TessBaseAPI()
            try {
                check(tess.init(model.prepare().path, "ita", TessBaseAPI.OEM_LSTM_ONLY))
                tess.pageSegMode = TessBaseAPI.PageSegMode.PSM_SPARSE_TEXT
                tess.setImage(bitmap)
                // Tesseract creates the results iterator after recognition.
                val recognizedText = tess.getUTF8Text()
                val lines = if (recognizedText.isNullOrBlank()) emptyList() else readLines(tess)
                return mapOf("width" to bitmap.width, "height" to bitmap.height, "lines" to lines)
            } finally {
                tess.recycle()
            }
        } finally {
            bitmap.recycle()
        }
    }

    private fun readLines(tess: TessBaseAPI, left: Int = 0, top: Int = 0): List<Map<String, Any>> {
        val iterator = tess.resultIterator ?: return emptyList()
        val level = TessBaseAPI.PageIteratorLevel.RIL_TEXTLINE
        return try {
            buildList {
                do {
                    val text = iterator.getUTF8Text(level)?.trim().orEmpty()
                    val bounds = iterator.getBoundingBox(level)
                    if (text.isNotEmpty() && bounds != null && bounds.size == 4) {
                        add(mapOf(
                            "text" to text,
                            "confidence" to iterator.confidence(level).toDouble(),
                            "box" to listOf(bounds[0] + left, bounds[1] + top, bounds[2] + left, bounds[3] + top),
                        ))
                    }
                } while (iterator.next(level))
            }
        } finally {
            iterator.delete()
        }
    }

    override fun close() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }
}
