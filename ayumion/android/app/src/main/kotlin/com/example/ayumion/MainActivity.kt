package com.example.ayumion

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.media.ToneGenerator
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

object SystemTimeSignals {
    var engine: FlutterEngine? = null

    fun changed() {
        val messenger = engine?.dartExecutor?.binaryMessenger ?: return
        MethodChannel(messenger, "ayumion/system_time").invokeMethod("changed", null)
    }
}

class MainActivity : FlutterActivity() {
    private var alarmPlayer: MediaPlayer? = null
    private var toneGenerator: ToneGenerator? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var toneRelease: Runnable? = null
    private var systemTimeReceiver: SystemTimeReceiver? = null

    override fun onStart() {
        super.onStart()
        if (systemTimeReceiver != null) {
            return
        }
        val receiver = SystemTimeReceiver()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, RECEIVER_EXPORTED)
        } else {
            registerReceiver(receiver, filter)
        }
        systemTimeReceiver = receiver
    }

    override fun onDestroy() {
        systemTimeReceiver?.let { unregisterReceiver(it) }
        systemTimeReceiver = null
        if (SystemTimeSignals.engine === flutterEngine) {
            SystemTimeSignals.engine = null
        }
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        SystemTimeSignals.engine = flutterEngine
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ayumion/running_timer_feedback",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    stopFeedback()
                    val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    val alarmVolume = audio.getStreamVolume(AudioManager.STREAM_ALARM)
                    val musicVolume = audio.getStreamVolume(AudioManager.STREAM_MUSIC)
                    val useAlarmStream = alarmVolume > 0
                    val vibrated = vibrateOnce()
                    val played = playAlarmOnce(useAlarmStream)
                    result.success(
                        mapOf(
                            "vibrated" to vibrated,
                            "hasVibrator" to (vibrator()?.hasVibrator() == true),
                            "played" to played.ok,
                            "source" to played.source,
                            "alarmVolume" to alarmVolume,
                            "musicVolume" to musicVolume,
                            "useAlarmStream" to useAlarmStream,
                        ),
                    )
                }
                "stop" -> {
                    stopFeedback()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun stopFeedback() {
        vibrator()?.cancel()
        val player = alarmPlayer
        alarmPlayer = null
        if (player != null) {
            player.setOnCompletionListener(null)
            try {
                if (player.isPlaying) {
                    player.stop()
                }
            } catch (_: Exception) {
            }
            player.release()
        }
        toneRelease?.let(mainHandler::removeCallbacks)
        toneRelease = null
        val tone = toneGenerator
        toneGenerator = null
        if (tone != null) {
            try {
                tone.stopTone()
            } catch (_: Exception) {
            }
            tone.release()
        }
    }

    private fun vibrateOnce(): Boolean {
        val vibrator = vibrator() ?: return false
        if (!vibrator.hasVibrator()) {
            return false
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(
                VibrationEffect.createOneShot(700, VibrationEffect.DEFAULT_AMPLITUDE),
            )
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(700)
        }
        return true
    }

    private fun vibrator(): Vibrator? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager =
                getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            manager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }
    }

    private fun playAlarmOnce(useAlarmStream: Boolean): PlayResult {
        val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        if (uri != null && startPlayer(uri, useAlarmStream)) {
            return PlayResult(ok = true, source = "ringtone")
        }
        return if (startTone(useAlarmStream)) {
            PlayResult(ok = true, source = "tone")
        } else {
            PlayResult(ok = false, source = "none")
        }
    }

    private fun startPlayer(uri: android.net.Uri, useAlarmStream: Boolean): Boolean {
        return try {
            val player = MediaPlayer()
            val usage = if (useAlarmStream) {
                AudioAttributes.USAGE_ALARM
            } else {
                AudioAttributes.USAGE_MEDIA
            }
            player.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(usage)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            player.setDataSource(applicationContext, uri)
            player.isLooping = false
            player.setOnCompletionListener {
                it.release()
                if (alarmPlayer === it) {
                    alarmPlayer = null
                }
            }
            player.prepare()
            player.start()
            alarmPlayer = player
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun startTone(useAlarmStream: Boolean): Boolean {
        return try {
            val stream = if (useAlarmStream) {
                AudioManager.STREAM_ALARM
            } else {
                AudioManager.STREAM_MUSIC
            }
            val tone = ToneGenerator(stream, 100)
            toneGenerator = tone
            val started = tone.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 900)
            val release = Runnable {
                if (toneGenerator === tone) {
                    tone.release()
                    toneGenerator = null
                    toneRelease = null
                }
            }
            toneRelease = release
            mainHandler.postDelayed(release, 1100)
            started
        } catch (_: Exception) {
            false
        }
    }
}

private data class PlayResult(val ok: Boolean, val source: String)
