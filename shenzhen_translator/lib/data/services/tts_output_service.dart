import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/models/app_language.dart';

abstract class TtsOutputServiceBase {
  Future<void> initialize({void Function(bool speaking)? onSpeakingChanged});
  Future<void> speak(
    String text, {
    required AppLanguage language,
    bool slow = false,
  });
  Future<void> stop();
}

class TtsOutputService implements TtsOutputServiceBase {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  final Map<String, String> _resolvedLocales = {};

  @override
  Future<void> initialize({
    void Function(bool speaking)? onSpeakingChanged,
  }) async {
    if (_initialized) return;
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playAndRecord,
          const [
            IosTextToSpeechAudioCategoryOptions.allowBluetooth,
            IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
            IosTextToSpeechAudioCategoryOptions.mixWithOthers,
            IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
          ],
          IosTextToSpeechAudioMode.spokenAudio,
        );
      }

      await _tts.awaitSpeakCompletion(true);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      _tts.setStartHandler(() => onSpeakingChanged?.call(true));
      _tts.setCompletionHandler(() => onSpeakingChanged?.call(false));
      _tts.setCancelHandler(() => onSpeakingChanged?.call(false));
      _tts.setErrorHandler((_) => onSpeakingChanged?.call(false));

      _initialized = true;
    } catch (_) {
      // Safe no-op in non-device test environments.
    }
  }

  Future<String> _resolveTtsLocale(AppLanguage language) async {
    final cached = _resolvedLocales[language.code];
    if (cached != null) return cached;

    for (final candidate in language.effectiveTtsCandidates) {
      try {
        final available = await _tts.isLanguageAvailable(candidate);
        if (available == true || available == 1) {
          _resolvedLocales[language.code] = candidate;
          return candidate;
        }
      } catch (_) {}
    }
    final fallback = language.effectiveTtsCandidates.first;
    _resolvedLocales[language.code] = fallback;
    return fallback;
  }

  @override
  Future<void> speak(
    String text, {
    required AppLanguage language,
    bool slow = false,
  }) async {
    if (text.trim().isEmpty) return;
    await initialize();
    try {
      final locale = await _resolveTtsLocale(language);
      await _tts.stop();
      await _tts.setLanguage(locale);
      await _tts.setSpeechRate(slow ? 0.34 : 0.48);
      await _tts.speak(text);
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
