import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_language.dart';
import '../../domain/models/conversation_entry.dart';
import '../../domain/models/trade_phrase.dart';
import '../data_sources/shenzhen_phrase_catalog.dart';
import '../services/mlkit_translation_service.dart';

class TranslatorRepository {
  TranslatorRepository({required MlKitTranslationServiceBase mlKitService})
    : _mlKitService = mlKitService;

  static const String _historyKey = 'shenzhen_conversation_history_v1';
  static const String _exchangeRateKey = 'shenzhen_rmb_to_myr_rate_v1';
  static const String _autoSpeakKey = 'shenzhen_auto_speak_v1';
  static const String _preferOfflineSttKey = 'shenzhen_prefer_offline_stt_v1';
  static const String _myLangKey = 'shenzhen_my_lang_code_v2';
  static const String _partnerLangKey = 'shenzhen_partner_lang_code_v2';

  final MlKitTranslationServiceBase _mlKitService;

  List<TradePhrase> get tradePhrases => ShenzhenPhraseCatalog.phrases;

  List<AppLanguage> get supportedLanguages => AppLanguageCatalog.allLanguages;

  Future<bool> isLanguageDownloaded(String langCode) =>
      _mlKitService.isLanguageDownloaded(langCode);

  Future<Set<String>> getDownloadedLanguages(Iterable<String> codesToCheck) =>
      _mlKitService.getDownloadedLanguageCodes(codesToCheck);

  Future<bool> downloadLanguage(
    String langCode, {
    void Function(String stepMessage)? onProgress,
  }) => _mlKitService.downloadLanguage(langCode, onProgress: onProgress);

  Future<bool> deleteLanguage(String langCode) =>
      _mlKitService.deleteLanguage(langCode);

  /// Hybrid offline translation across ANY pair of the 59 ML Kit languages:
  /// 1. Curated phrasebook exact match (for ms / en / zh pairs, includes Pinyin)
  /// 2. Google ML Kit On-Device Neural Translation (for ANY downloaded language pair!)
  /// 3. Built-in Shenzhen Offline Fallback / helpful download prompt
  Future<TranslationResult> translate(
    String sourceText, {
    required AppLanguage sourceLanguage,
    required AppLanguage targetLanguage,
  }) async {
    final trimmed = sourceText.trim();
    if (trimmed.isEmpty) {
      return const TranslationResult(
        translatedText: '',
        engine: TranslationSourceEngine.phrasebook,
      );
    }

    if (sourceLanguage.code == targetLanguage.code) {
      return TranslationResult(
        translatedText: trimmed,
        engine: TranslationSourceEngine.phrasebook,
      );
    }

    // 1. Check exact phrasebook match for Malay / English / Chinese
    final exactMatch = ShenzhenPhraseCatalog.findExactPairMatch(
      trimmed,
      sourceLangCode: sourceLanguage.code,
      targetLangCode: targetLanguage.code,
    );
    if (exactMatch != null) {
      return TranslationResult(
        translatedText: exactMatch.text,
        pinyin: exactMatch.pinyin,
        engine: TranslationSourceEngine.phrasebook,
      );
    }

    // 2. Google ML Kit On-Device Neural Translation (supports all 59 languages!)
    final neuralTranslated = await _mlKitService.translateIfReady(
      trimmed,
      source: sourceLanguage,
      target: targetLanguage,
    );
    if (neuralTranslated != null && neuralTranslated.trim().isNotEmpty) {
      return TranslationResult(
        translatedText: neuralTranslated.trim(),
        engine: TranslationSourceEngine.mlKitOffline,
      );
    }

    // 3. Built-in Offline Dictionary / Download Prompt Fallback
    final fallback = ShenzhenPhraseCatalog.fallbackTranslate(
      trimmed,
      sourceLangCode: sourceLanguage.code,
      targetLangCode: targetLanguage.code,
      targetLangName: targetLanguage.name,
    );
    return TranslationResult(
      translatedText: fallback.text,
      pinyin: fallback.pinyin,
      engine: TranslationSourceEngine.offlineDictionary,
    );
  }

  Future<String> loadMyLanguageCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_myLangKey) ?? 'ms';
    } catch (_) {
      return 'ms';
    }
  }

  Future<void> saveMyLanguageCode(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_myLangKey, code);
    } catch (_) {}
  }

  Future<String> loadPartnerLanguageCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_partnerLangKey) ?? 'zh';
    } catch (_) {
      return 'zh';
    }
  }

  Future<void> savePartnerLanguageCode(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_partnerLangKey, code);
    } catch (_) {}
  }

  Future<List<ConversationEntry>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_historyKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<Object?>;
      return decoded
          .whereType<Map<String, Object?>>()
          .map(ConversationEntry.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHistory(List<ConversationEntry> entries) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final trimmed = entries.take(60).map((e) => e.toJson()).toList();
      await prefs.setString(_historyKey, jsonEncode(trimmed));
    } catch (_) {}
  }

  Future<double> loadRmbToMyrRate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_exchangeRateKey) ?? 0.62;
    } catch (_) {
      return 0.62;
    }
  }

  Future<void> saveRmbToMyrRate(double rate) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_exchangeRateKey, rate);
    } catch (_) {}
  }

  Future<bool> loadAutoSpeak() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_autoSpeakKey) ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> saveAutoSpeak(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_autoSpeakKey, enabled);
    } catch (_) {}
  }

  Future<bool> loadPreferOfflineStt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_preferOfflineSttKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> savePreferOfflineStt(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_preferOfflineSttKey, enabled);
    } catch (_) {}
  }

  Future<void> dispose() => _mlKitService.dispose();
}
