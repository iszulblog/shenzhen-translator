package com.example.shenzhen_translator

import android.content.Intent
import android.provider.Settings
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.quasar.shenzhen_translator/system_settings"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openTtsSettings" -> {
                        val opened = tryStartIntent(Intent("com.android.settings.TTS_SETTINGS")) ||
                            tryStartIntent(Intent(TextToSpeech.Engine.ACTION_INSTALL_TTS_DATA)) ||
                            tryStartIntent(Intent(Settings.ACTION_SETTINGS))
                        result.success(opened)
                    }
                    "openVoiceInputSettings" -> {
                        val opened = tryStartIntent(
                            Intent("com.google.android.voicesearch.greco3.languagepack.InstallActivity")
                        ) ||
                            tryStartIntent(Intent(Settings.ACTION_VOICE_INPUT_SETTINGS)) ||
                            tryStartIntent(Intent(Settings.ACTION_LOCALE_SETTINGS)) ||
                            tryStartIntent(Intent(Settings.ACTION_SETTINGS))
                        result.success(opened)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun tryStartIntent(intent: Intent): Boolean {
        return try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }
}
