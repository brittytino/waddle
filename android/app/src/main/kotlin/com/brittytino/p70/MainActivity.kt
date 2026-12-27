package com.brittytino.p70

import android.annotation.SuppressLint
import android.content.ComponentName
import android.content.Intent
import android.media.MediaMetadata
import android.media.session.MediaController
import android.media.session.MediaSessionManager
import android.media.session.PlaybackState
import android.net.Uri
import android.os.PowerManager
import android.provider.Settings
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/** Small things only Android itself can do. Called from lib/services/native.dart. */
class MainActivity : FlutterFragmentActivity() {
    private var voice: TextToSpeech? = null
    private val health by lazy { Health(this) }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        health.register()
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "waddle/native").setMethodCallHandler { call, result ->
            try {
                handle(call, result)
            } catch (e: Exception) {
                result.error("failed", e.message, null)
            }
        }
    }

    override fun onDestroy() {
        voice?.shutdown()
        health.close()
        super.onDestroy()
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "speak" -> { speak(call.arguments as String); result.success(null) }
            "mayRunLong" -> result.success(getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName))
            "askToRunLong" -> { askToRunLong(); result.success(null) }
            "sendToClaude" -> result.success(sendToClaude(call.arguments as String))
            "seesMusic" -> result.success(seesMusic())
            "askToSeeMusic" -> { startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)); result.success(null) }
            "playing" -> result.success(playing())
            "music" -> { control(call.arguments as String); result.success(null) }
            "healthState" -> result.success(health.state())
            "installHealth" -> { health.install(); result.success(null) }
            "askHealth" -> health.ask(result)
            "healthGranted" -> health.granted(result)
            "readHealth" -> health.read((call.arguments as Number).toLong(), result)
            "healthRoute" -> health.route(call.arguments as String, result)
            else -> result.notImplemented()
        }
    }

    /** Speaks over the music, which gets quieter for a moment. */
    private fun speak(text: String) {
        val ready = voice
        if (ready != null) {
            ready.speak(text, TextToSpeech.QUEUE_ADD, null, "waddle")
            return
        }
        voice = TextToSpeech(applicationContext) { status ->
            if (status == TextToSpeech.SUCCESS) {
                voice?.language = Locale.UK
                voice?.speak(text, TextToSpeech.QUEUE_ADD, null, "waddle")
            } else {
                voice = null
            }
        }
    }

    @SuppressLint("BatteryLife") // Recording a route with the screen off is what the exception is for.
    private fun askToRunLong() {
        val direct = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:$packageName"))
        try {
            startActivity(direct)
        } catch (_: Exception) {
            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
        }
    }

    private fun sendToClaude(text: String): Boolean {
        val intent = Intent(Intent.ACTION_SEND).setType("text/plain").setPackage("com.anthropic.claude").putExtra(Intent.EXTRA_TEXT, text)
        if (intent.resolveActivity(packageManager) == null) return false
        startActivity(intent)
        return true
    }

    // Music. Android only tells an app what is playing when the user gave it notification access.

    private fun seesMusic() = Settings.Secure.getString(contentResolver, "enabled_notification_listeners").orEmpty().contains(ComponentName(this, MusicAccess::class.java).flattenToString())

    private fun player(): MediaController? {
        if (!seesMusic()) return null
        val all = getSystemService(MediaSessionManager::class.java).getActiveSessions(ComponentName(this, MusicAccess::class.java))
        return all.firstOrNull { it.playbackState?.state == PlaybackState.STATE_PLAYING } ?: all.firstOrNull()
    }

    private fun playing(): Map<String, Any?>? {
        val p = player() ?: return null
        val m = p.metadata ?: return null
        val app = try {
            packageManager.getApplicationLabel(packageManager.getApplicationInfo(p.packageName, 0)).toString()
        } catch (_: Exception) {
            ""
        }
        return mapOf(
            "title" to m.getString(MediaMetadata.METADATA_KEY_TITLE),
            "artist" to m.getString(MediaMetadata.METADATA_KEY_ARTIST),
            "app" to app,
            "on" to (p.playbackState?.state == PlaybackState.STATE_PLAYING),
        )
    }

    private fun control(action: String) {
        val p = player() ?: return
        when (action) {
            "next" -> p.transportControls.skipToNext()
            "previous" -> p.transportControls.skipToPrevious()
            else -> if (p.playbackState?.state == PlaybackState.STATE_PLAYING) p.transportControls.pause() else p.transportControls.play()
        }
    }
}
