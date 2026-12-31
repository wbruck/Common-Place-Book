package com.tallbutaverage.commonplacebook

import android.content.Intent
import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var shareChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        shareChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SHARE_CHANNEL,
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    // Dart asks once on startup whether this launch came from
                    // the share sheet (ACTION_SEND cold start).
                    "getInitialShare" -> result.success(consumeShare(intent))
                    else -> result.notImplemented()
                }
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            TEXT_RECOGNITION_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "recognizeText" -> recognizeText(call.argument<String>("path"), result)
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Scan Text on Android: recognizes Latin-script text in an image file
     * with Google ML Kit's bundled model. Replies with the recognized text
     * (empty when none was found). Dart side: NativeTextRecognitionService.
     */
    private fun recognizeText(path: String?, result: MethodChannel.Result) {
        if (path == null) {
            result.error("bad_args", "Missing image path", null)
            return
        }
        val image = try {
            // fromFilePath applies the file's EXIF orientation.
            InputImage.fromFilePath(this, Uri.fromFile(File(path)))
        } catch (e: Exception) {
            result.error("recognition_failed", e.message, null)
            return
        }
        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        recognizer.process(image)
            .addOnSuccessListener { result.success(it.text) }
            .addOnFailureListener { result.error("recognition_failed", it.message, null) }
            .addOnCompleteListener { recognizer.close() }
    }

    // Share delivered while the app is already running (launchMode singleTop).
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val share = consumeShare(intent) ?: return
        shareChannel?.invokeMethod("shareReceived", share)
    }

    /**
     * Extracts shared text/title from an ACTION_SEND intent, or null when the
     * intent is not a (non-empty) text share. Consuming clears the action so a
     * Dart hot restart or repeated getInitialShare cannot re-deliver the same
     * share.
     */
    private fun consumeShare(intent: Intent?): Map<String, String>? {
        if (intent?.action != Intent.ACTION_SEND) return null
        if (intent.type?.startsWith("text/") != true) return null
        val text = intent.getStringExtra(Intent.EXTRA_TEXT)?.trim().orEmpty()
        val title = intent.getStringExtra(Intent.EXTRA_SUBJECT)?.trim().orEmpty()
        if (text.isEmpty() && title.isEmpty()) return null
        intent.action = Intent.ACTION_MAIN
        return buildMap {
            if (text.isNotEmpty()) put("text", text)
            if (title.isNotEmpty()) put("title", title)
        }
    }

    private companion object {
        const val SHARE_CHANNEL = "com.tallbutaverage.commonplacebook/share"
        const val TEXT_RECOGNITION_CHANNEL =
            "com.tallbutaverage.commonplacebook/text_recognition"
    }
}
