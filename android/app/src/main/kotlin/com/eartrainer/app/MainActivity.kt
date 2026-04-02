package com.eartrainer.app

import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.PI
import kotlin.math.pow
import kotlin.math.sin

class MainActivity : FlutterActivity() {

    private val AUDIO_CHANNEL = "com.eartrainer.app/audio"
    private val LOCK_SCREEN_CHANNEL = "com.eartrainer.app/lock_screen"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // ── Audio channel ────────────────────────────────────────────────
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "playNote" -> {
                    val freq = call.argument<Double>("frequency") ?: 440.0
                    val duration = call.argument<Double>("duration") ?: 0.6
                    AudioBridge.playNote(freq, duration)
                    result.success(null)
                }
                "setVolume" -> {
                    val volume = call.argument<Double>("volume") ?: 0.8
                    AudioBridge.volume = volume.toFloat()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // ── Lock screen channel ──────────────────────────────────────────
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            LOCK_SCREEN_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAccessibilityGranted" -> {
                    result.success(
                        EarTrainerAccessibilityService.isEnabled(this)
                    )
                }
                "requestAccessibility" -> {
                    val intent = Intent(
                        android.provider.Settings.ACTION_ACCESSIBILITY_SETTINGS
                    )
                    startActivity(intent)
                    result.success(null)
                }
                "enableLockScreen" -> {
                    LockScreenManager.enable(this)
                    result.success(null)
                }
                "disableLockScreen" -> {
                    LockScreenManager.disable(this)
                    result.success(null)
                }
                "grantUnlock" -> {
                    LockScreenManager.grantUnlock(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}

// ── Audio synthesis engine ────────────────────────────────────────────────

object AudioBridge {
    var volume: Float = 0.8f
    private val sampleRate = 44100
    private var currentTrack: AudioTrack? = null

    fun playNote(frequency: Double, duration: Double) {
        Thread {
            currentTrack?.stop()
            currentTrack?.release()

            val numSamples = (sampleRate * duration).toInt()
            val samples = ShortArray(numSamples)

            val attackSamples = (sampleRate * 0.01).toInt()
            val decaySamples  = (sampleRate * 0.10).toInt()
            val releaseSamples = (sampleRate * 0.20).toInt()
            val sustainLevel = 0.5

            for (i in 0 until numSamples) {
                val t = i.toDouble() / sampleRate

                // Additive synthesis - piano-like timbre
                var sample = 0.0
                sample += sin(2 * PI * frequency * t)
                sample += 0.40 * sin(2 * PI * frequency * 2 * t)
                sample += 0.20 * sin(2 * PI * frequency * 3 * t)
                sample += 0.10 * sin(2 * PI * frequency * 4 * t)
                sample += 0.05 * sin(2 * PI * frequency * 6 * t)
                sample /= 1.75 // normalize

                // ADSR envelope
                val envelope = when {
                    i < attackSamples -> {
                        i.toDouble() / attackSamples
                    }
                    i < attackSamples + decaySamples -> {
                        val p = (i - attackSamples).toDouble() / decaySamples
                        1.0 - (1.0 - sustainLevel) * p
                    }
                    i >= numSamples - releaseSamples -> {
                        val p = (i - (numSamples - releaseSamples)).toDouble() / releaseSamples
                        sustainLevel * (1.0 - p)
                    }
                    else -> sustainLevel
                }

                samples[i] = (sample * envelope * volume * 32767).toInt().toShort()
            }

            val audioAttrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                .build()

            val audioFormat = AudioFormat.Builder()
                .setSampleRate(sampleRate)
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                .build()

            val bufferSize = AudioTrack.getMinBufferSize(
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )

            val track = AudioTrack.Builder()
                .setAudioAttributes(audioAttrs)
                .setAudioFormat(audioFormat)
                .setBufferSizeInBytes(maxOf(bufferSize, numSamples * 2))
                .setTransferMode(AudioTrack.MODE_STATIC)
                .build()

            track.write(samples, 0, numSamples)
            track.play()

            currentTrack = track

            Thread.sleep((duration * 1000).toLong() + 100)
            track.stop()
            track.release()
        }.start()
    }
}
