import 'package:flutter/foundation.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../domain/models/app_language.dart';

abstract class MlKitTranslationServiceBase {
  Future<bool> isLanguageDownloaded(String langCode);
  Future<Set<String>> getDownloadedLanguageCodes(Iterable<String> codesToCheck);
  Future<bool> downloadLanguage(
    String langCode, {
    void Function(String stepMessage)? onProgress,
  });
  Future<bool> deleteLanguage(String langCode);
  Future<String?> translateIfReady(
    String text, {
    required AppLanguage source,
    required AppLanguage target,
  });
  Future<void> dispose();
}

class MlKitTranslationService implements MlKitTranslationServiceBase {
  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  final Map<String, OnDeviceTranslator> _translators = {};

  bool get _isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<bool> isLanguageDownloaded(String langCode) async {
    if (!_isSupportedPlatform) return false;
    try {
      return await _modelManager.isModelDownloaded(langCode);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Set<String>> getDownloadedLanguageCodes(
    Iterable<String> codesToCheck,
  ) async {
    if (!_isSupportedPlatform) return const {};
    final downloaded = <String>{};
    for (final code in codesToCheck) {
      if (await isLanguageDownloaded(code)) {
        downloaded.add(code);
      }
    }
    return downloaded;
  }

  @override
  Future<bool> downloadLanguage(
    String langCode, {
    void Function(String stepMessage)? onProgress,
  }) async {
    if (!_isSupportedPlatform) return false;
    try {
      // Ensure English pivot is always present for non-English language pairs
      if (langCode != 'en') {
        final enReady = await isLanguageDownloaded('en');
        if (!enReady) {
          onProgress?.call('Memuat turun model asas English (~30MB)...');
          await _modelManager.downloadModel('en', isWifiRequired: false);
        }
      }

      final lang = AppLanguageCatalog.byCode(langCode);
      onProgress?.call('Memuat turun pek ${lang.name} (~30MB)...');
      return await _modelManager.downloadModel(langCode, isWifiRequired: false);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> deleteLanguage(String langCode) async {
    if (!_isSupportedPlatform) return false;
    try {
      // Close any cached translators using this language code
      final keysToRemove = _translators.keys
          .where(
            (k) => k.startsWith('$langCode->') || k.endsWith('->$langCode'),
          )
          .toList();
      for (final k in keysToRemove) {
        await _translators.remove(k)?.close();
      }
      return await _modelManager.deleteModel(langCode);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String?> translateIfReady(
    String text, {
    required AppLanguage source,
    required AppLanguage target,
  }) async {
    if (source.code == target.code) return text;
    if (!_isSupportedPlatform) return null;

    final srcReady = await isLanguageDownloaded(source.code);
    final dstReady = await isLanguageDownloaded(target.code);
    if (!srcReady || !dstReady) {
      return null;
    }

    try {
      final key = '${source.code}->${target.code}';
      final translator = _translators.putIfAbsent(
        key,
        () => OnDeviceTranslator(
          sourceLanguage: source.mlKitLanguage,
          targetLanguage: target.mlKitLanguage,
        ),
      );
      return await translator.translateText(text);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> dispose() async {
    for (final translator in _translators.values) {
      await translator.close();
    }
    _translators.clear();
  }
}
