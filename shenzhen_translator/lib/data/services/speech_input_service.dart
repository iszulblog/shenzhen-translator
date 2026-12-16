import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../domain/models/app_language.dart';

abstract class SpeechInputServiceBase {
  bool get isListening;
  Future<bool> ensureInitialized({
    void Function(String status)? onStatus,
    void Function(String errorMessage)? onError,
  });
  Future<bool> startListening({
    required AppLanguage language,
    required bool preferOnDevice,
    required void Function(String recognizedWords, bool isFinal) onResult,
    void Function(double soundLevel)? onSoundLevel,
  });
  Future<void> stopListening();
  String resolveLocaleFor(AppLanguage language);
}

class SpeechInputService implements SpeechInputServiceBase {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  List<LocaleName> _locales = const [];
  final Map<String, String> _resolvedCache = {};

  void Function(String status)? _statusListener;
  void Function(String errorMessage)? _errorListener;

  @override
  bool get isListening => _speech.isListening;

  @override
  String resolveLocaleFor(AppLanguage language) {
    final cached = _resolvedCache[language.code];
    if (cached != null) return cached;

    final resolved = _pickLocale(
      language.effectiveSttCandidates,
      fallback: language.effectiveSttCandidates.first,
    );
    if (_locales.isNotEmpty) {
      _resolvedCache[language.code] = resolved;
    }
    return resolved;
  }

  @override
  Future<bool> ensureInitialized({
    void Function(String status)? onStatus,
    void Function(String errorMessage)? onError,
  }) async {
    if (onStatus != null) _statusListener = onStatus;
    if (onError != null) _errorListener = onError;

    if (_initialized) return true;

    try {
      _initialized = await _speech.initialize(
        onStatus: (status) => _statusListener?.call(status),
        onError: (SpeechRecognitionError err) {
          _errorListener?.call(_friendlySpeechError(err.errorMsg));
        },
      );
      if (!_initialized) {
        _errorListener?.call(
          'Kebenaran mikrofon diperlukan atau servis suara belum sedia. Sila benarkan akses mikrofon dalam Tetapan telefon.',
        );
      } else {
        _locales = await _speech.locales();
        _resolvedCache.clear();
      }
      return _initialized;
    } catch (e) {
      _errorListener?.call('Servis pengecaman suara tidak tersedia: $e');
      return false;
    }
  }

  String _pickLocale(List<String> candidates, {required String fallback}) {
    if (_locales.isEmpty) return fallback;
    for (final candidate in candidates) {
      final normCandidate = candidate.toLowerCase().replaceAll('-', '_');
      for (final loc in _locales) {
        final normLoc = loc.localeId.toLowerCase().replaceAll('-', '_');
        if (normLoc == normCandidate ||
            normLoc.startsWith('${normCandidate}_')) {
          return loc.localeId;
        }
      }
    }
    return fallback;
  }

  String _friendlySpeechError(String code) {
    final lower = code.toLowerCase();
    if (lower.contains('error_no_match') ||
        lower.contains('error_speech_timeout')) {
      return 'Tiada suara dikesan. Sila bercakap lebih dekat dengan mikrofon.';
    }
    if (lower.contains('language_unavailable') ||
        lower.contains('not_installed')) {
      return 'Pek suara sistem Android untuk bahasa ini belum dipasang. Buka menu "Bahasa Offline" di atas -> "Pek Mikrofon Offline".';
    }
    if (lower.contains('network')) {
      return 'Tiada internet & pek suara offline sistem bagi bahasa ini belum dipasang dalam Tetapan Suara Android (atau guna Taip Teks).';
    }
    return 'Gangguan mikrofon ($code). Cuba tekan semula.';
  }

  @override
  Future<bool> startListening({
    required AppLanguage language,
    required bool preferOnDevice,
    required void Function(String recognizedWords, bool isFinal) onResult,
    void Function(double soundLevel)? onSoundLevel,
  }) async {
    final ready = await ensureInitialized();
    if (!ready) return false;

    if (_speech.isListening) {
      await _speech.stop();
    }

    final localeId = resolveLocaleFor(language);

    Future<bool> attemptListen(bool onDeviceFlag) async {
      try {
        await _speech.listen(
          onSoundLevelChange: onSoundLevel,
          listenOptions: SpeechListenOptions(
            localeId: localeId,
            listenFor: const Duration(seconds: 30),
            pauseFor: const Duration(seconds: 3),
            partialResults: true,
            onDevice: onDeviceFlag,
            listenMode: ListenMode.dictation,
            cancelOnError: false,
          ),
          onResult: (SpeechRecognitionResult result) {
            onResult(result.recognizedWords, result.finalResult);
          },
        );
        return true;
      } catch (_) {
        return false;
      }
    }

    if (preferOnDevice) {
      final ok = await attemptListen(true);
      if (ok) return true;
    }
    return attemptListen(false);
  }

  @override
  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }
}
