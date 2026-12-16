import 'package:flutter/foundation.dart';

import '../../../../data/data_sources/shenzhen_phrase_catalog.dart';
import '../../../../data/repositories/translator_repository.dart';
import '../../../../data/services/speech_input_service.dart';
import '../../../../data/services/system_settings_service.dart';
import '../../../../data/services/tts_output_service.dart';
import '../../../../domain/models/app_language.dart';
import '../../../../domain/models/conversation_entry.dart';
import '../../../../domain/models/trade_phrase.dart';

class TranslatorViewModel extends ChangeNotifier {
  TranslatorViewModel({
    required TranslatorRepository repository,
    required SpeechInputServiceBase speechService,
    required TtsOutputServiceBase ttsService,
    SystemSettingsService? systemSettingsService,
  }) : _repository = repository,
       _speechService = speechService,
       _ttsService = ttsService,
       _systemSettingsService =
           systemSettingsService ?? SystemSettingsService();

  final TranslatorRepository _repository;
  final SpeechInputServiceBase _speechService;
  final TtsOutputServiceBase _ttsService;
  final SystemSettingsService _systemSettingsService;

  List<ConversationEntry> _entries = [];
  List<ConversationEntry> get entries => List.unmodifiable(_entries);

  List<TradePhrase> get allPhrases => _repository.tradePhrases;
  List<AppLanguage> get supportedLanguages => _repository.supportedLanguages;

  AppLanguage _myLanguage = AppLanguageCatalog.malay;
  AppLanguage get myLanguage => _myLanguage;

  AppLanguage _partnerLanguage = AppLanguageCatalog.chinese;
  AppLanguage get partnerLanguage => _partnerLanguage;

  final Set<String> _downloadedCodes = {};
  Set<String> get downloadedCodes => Set.unmodifiable(_downloadedCodes);

  bool isLanguageDownloaded(String code) => _downloadedCodes.contains(code);

  bool get isActivePairOfflineReady {
    final needsPivot = _myLanguage.code != 'en' && _partnerLanguage.code != 'en';
    final pivotOk = !needsPivot || _downloadedCodes.contains('en');
    return pivotOk &&
        _downloadedCodes.contains(_myLanguage.code) &&
        _downloadedCodes.contains(_partnerLanguage.code);
  }

  String? _downloadingLangCode;
  String? get downloadingLangCode => _downloadingLangCode;

  bool _isDownloadingBulk = false;
  bool get isDownloadingModels =>
      _isDownloadingBulk || _downloadingLangCode != null;

  String? _downloadProgressMessage;
  String? get downloadProgressMessage => _downloadProgressMessage;

  bool _isListening = false;
  bool get isListening => _isListening;

  SpeakerSlot? _activeListeningSlot;
  SpeakerSlot? get activeListeningSlot => _activeListeningSlot;

  SpeakerSlot _manualInputSlot = SpeakerSlot.myLanguage;
  SpeakerSlot get manualInputSlot => _manualInputSlot;

  String _liveRecognizedWords = '';
  String get liveRecognizedWords => _liveRecognizedWords;

  double _soundLevel = 0.0;
  double get soundLevel => _soundLevel;

  bool _isTranslating = false;
  bool get isTranslating => _isTranslating;

  bool _isSpeaking = false;
  bool get isSpeaking => _isSpeaking;

  bool _autoSpeak = true;
  bool get autoSpeak => _autoSpeak;

  bool _preferOfflineStt = false;
  bool get preferOfflineStt => _preferOfflineStt;

  double _rmbToMyrRate = 0.62;
  double get rmbToMyrRate => _rmbToMyrRate;

  String? _errorBanner;
  String? get errorBanner => _errorBanner;

  bool _committedCurrentUtterance = false;

  Future<void> initialize() async {
    await _ttsService.initialize(
      onSpeakingChanged: (speaking) {
        _isSpeaking = speaking;
        notifyListeners();
      },
    );

    final savedMy = await _repository.loadMyLanguageCode();
    final savedPartner = await _repository.loadPartnerLanguageCode();
    _myLanguage = AppLanguageCatalog.byCode(savedMy);
    _partnerLanguage = AppLanguageCatalog.byCode(savedPartner);

    _entries = await _repository.loadHistory();
    _rmbToMyrRate = await _repository.loadRmbToMyrRate();
    _autoSpeak = await _repository.loadAutoSpeak();
    _preferOfflineStt = await _repository.loadPreferOfflineStt();

    await refreshFeaturedAndActiveModelStatuses();
    notifyListeners();
  }

  Future<void> refreshFeaturedAndActiveModelStatuses() async {
    final codesToCheck = <String>{
      _myLanguage.code,
      _partnerLanguage.code,
      'en',
      ...supportedLanguages.where((l) => l.isFeatured).map((l) => l.code),
    };
    final ready = await _repository.getDownloadedLanguages(codesToCheck);
    _downloadedCodes
      ..removeAll(codesToCheck)
      ..addAll(ready);
    notifyListeners();
  }

  Future<void> refreshAll59LanguageStatuses() async {
    final allCodes = supportedLanguages.map((l) => l.code).toList();
    final ready = await _repository.getDownloadedLanguages(allCodes);
    _downloadedCodes
      ..clear()
      ..addAll(ready);
    notifyListeners();
  }

  Future<void> setMyLanguage(AppLanguage language) async {
    if (language.code == _partnerLanguage.code) {
      await swapLanguages();
      return;
    }
    _myLanguage = language;
    notifyListeners();
    await _repository.saveMyLanguageCode(language.code);
    final downloaded = await _repository.isLanguageDownloaded(language.code);
    if (downloaded) {
      _downloadedCodes.add(language.code);
      notifyListeners();
    }
  }

  Future<void> setPartnerLanguage(AppLanguage language) async {
    if (language.code == _myLanguage.code) {
      await swapLanguages();
      return;
    }
    _partnerLanguage = language;
    notifyListeners();
    await _repository.savePartnerLanguageCode(language.code);
    final downloaded = await _repository.isLanguageDownloaded(language.code);
    if (downloaded) {
      _downloadedCodes.add(language.code);
      notifyListeners();
    }
  }

  Future<void> swapLanguages() async {
    final prevMy = _myLanguage;
    _myLanguage = _partnerLanguage;
    _partnerLanguage = prevMy;
    notifyListeners();
    await _repository.saveMyLanguageCode(_myLanguage.code);
    await _repository.savePartnerLanguageCode(_partnerLanguage.code);
  }

  void clearError() {
    if (_errorBanner != null) {
      _errorBanner = null;
      notifyListeners();
    }
  }

  void toggleManualSlot() {
    _manualInputSlot = _manualInputSlot == SpeakerSlot.myLanguage
        ? SpeakerSlot.partnerLanguage
        : SpeakerSlot.myLanguage;
    notifyListeners();
  }

  Future<void> setAutoSpeak(bool value) async {
    _autoSpeak = value;
    notifyListeners();
    await _repository.saveAutoSpeak(value);
  }

  Future<void> setPreferOfflineStt(bool value) async {
    _preferOfflineStt = value;
    notifyListeners();
    await _repository.savePreferOfflineStt(value);
  }

  Future<void> updateExchangeRate(double newRate) async {
    if (newRate <= 0) return;
    _rmbToMyrRate = newRate;
    notifyListeners();
    await _repository.saveRmbToMyrRate(newRate);
  }

  /// Downloads any single language model from the 59-language catalog.
  Future<bool> downloadSingleLanguage(String langCode) async {
    if (isDownloadingModels) return false;
    _downloadingLangCode = langCode;
    final lang = AppLanguageCatalog.byCode(langCode);
    _downloadProgressMessage = 'Memuat turun ${lang.name} (~30MB)...';
    _errorBanner = null;
    notifyListeners();

    final ok = await _repository.downloadLanguage(
      langCode,
      onProgress: (msg) {
        _downloadProgressMessage = msg;
        notifyListeners();
      },
    );

    final verified = await _repository.isLanguageDownloaded(langCode);
    final enVerified = await _repository.isLanguageDownloaded('en');
    if (verified) _downloadedCodes.add(langCode);
    if (enVerified) _downloadedCodes.add('en');

    _downloadingLangCode = null;
    _downloadProgressMessage = null;
    if (!ok && !verified) {
      _errorBanner =
          'Gagal memuat turun pek ${lang.name}. Pastikan internet/roaming aktif seketika untuk muat turun.';
    }
    notifyListeners();
    return ok || verified;
  }

  /// Deletes a downloaded language model to free storage space.
  Future<bool> deleteSingleLanguage(String langCode) async {
    if (isDownloadingModels) return false;
    final ok = await _repository.deleteLanguage(langCode);
    if (ok) {
      _downloadedCodes.remove(langCode);
      notifyListeners();
    }
    return ok;
  }

  /// Downloads both currently selected languages (+ English pivot) in 1 tap.
  Future<bool> downloadActivePairModels() async {
    if (isDownloadingModels) return false;
    _isDownloadingBulk = true;
    _errorBanner = null;
    notifyListeners();

    final needed = <String>{'en', _myLanguage.code, _partnerLanguage.code};
    var allOk = true;
    for (final code in needed) {
      if (_downloadedCodes.contains(code)) continue;
      final lang = AppLanguageCatalog.byCode(code);
      _downloadingLangCode = code;
      _downloadProgressMessage = 'Memuat turun ${lang.name} (~30MB)...';
      notifyListeners();

      final ok = await _repository.downloadLanguage(
        code,
        onProgress: (msg) {
          _downloadProgressMessage = msg;
          notifyListeners();
        },
      );
      final verified = await _repository.isLanguageDownloaded(code);
      if (ok || verified) {
        _downloadedCodes.add(code);
      } else {
        allOk = false;
      }
    }

    _isDownloadingBulk = false;
    _downloadingLangCode = null;
    _downloadProgressMessage = null;
    if (!allOk && !isActivePairOfflineReady) {
      _errorBanner =
          'Gagal memuat turun pek AI. Pastikan internet/roaming aktif buat sementara untuk muat turun pertama (~30MB satu bahasa).';
    }
    notifyListeners();
    return allOk || isActivePairOfflineReady;
  }

  AppLanguage _sourceForSlot(SpeakerSlot slot) =>
      slot == SpeakerSlot.myLanguage ? _myLanguage : _partnerLanguage;

  AppLanguage _targetForSlot(SpeakerSlot slot) =>
      slot == SpeakerSlot.myLanguage ? _partnerLanguage : _myLanguage;

  Future<void> toggleVoiceCapture(SpeakerSlot slot) async {
    clearError();
    if (_isListening) {
      if (_activeListeningSlot == slot) {
        await finishListeningAndTranslate();
        return;
      } else {
        await _speechService.stopListening();
      }
    }

    await _ttsService.stop();
    _liveRecognizedWords = '';
    _soundLevel = 0.0;
    _committedCurrentUtterance = false;
    _activeListeningSlot = slot;
    _isListening = true;
    notifyListeners();

    final initialized = await _speechService.ensureInitialized(
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && _isListening) {
          if (_liveRecognizedWords.trim().isNotEmpty &&
              !_committedCurrentUtterance) {
            finishListeningAndTranslate();
          } else {
            _isListening = false;
            _activeListeningSlot = null;
            _soundLevel = 0.0;
            notifyListeners();
          }
        }
      },
      onError: (errMsg) {
        _errorBanner = errMsg;
        _isListening = false;
        _activeListeningSlot = null;
        _soundLevel = 0.0;
        notifyListeners();
      },
    );

    if (!initialized) {
      _isListening = false;
      _activeListeningSlot = null;
      notifyListeners();
      return;
    }

    final spokenLanguage = _sourceForSlot(slot);
    final started = await _speechService.startListening(
      language: spokenLanguage,
      preferOnDevice: _preferOfflineStt,
      onSoundLevel: (level) {
        _soundLevel = level;
        notifyListeners();
      },
      onResult: (words, isFinal) {
        _liveRecognizedWords = words;
        notifyListeners();
        if (isFinal &&
            words.trim().isNotEmpty &&
            !_committedCurrentUtterance) {
          finishListeningAndTranslate();
        }
      },
    );

    if (!started) {
      _isListening = false;
      _activeListeningSlot = null;
      _errorBanner ??=
          'Tidak dapat memulakan mikrofon untuk ${spokenLanguage.name}. Sila semak kebenaran mikrofon atau taip teks.';
      notifyListeners();
    }
  }

  Future<void> cancelListening() async {
    _committedCurrentUtterance = true;
    await _speechService.stopListening();
    _isListening = false;
    _activeListeningSlot = null;
    _liveRecognizedWords = '';
    _soundLevel = 0.0;
    notifyListeners();
  }

  Future<void> finishListeningAndTranslate() async {
    if (_committedCurrentUtterance) return;
    _committedCurrentUtterance = true;
    final slot = _activeListeningSlot ?? SpeakerSlot.myLanguage;
    final capturedText = _liveRecognizedWords.trim();

    await _speechService.stopListening();
    _isListening = false;
    _activeListeningSlot = null;
    _liveRecognizedWords = '';
    _soundLevel = 0.0;
    notifyListeners();

    if (capturedText.isEmpty) return;
    await translateAndSpeak(capturedText, slot: slot);
  }

  Future<ConversationEntry?> translateAndSpeak(
    String text, {
    required SpeakerSlot slot,
    bool? forceSpeak,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return null;

    clearError();
    _isTranslating = true;
    notifyListeners();

    final sourceLang = _sourceForSlot(slot);
    final targetLang = _targetForSlot(slot);

    try {
      final result = await _repository.translate(
        clean,
        sourceLanguage: sourceLang,
        targetLanguage: targetLang,
      );
      final entry = ConversationEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        sourceLangCode: sourceLang.code,
        targetLangCode: targetLang.code,
        speakerSlot: slot,
        sourceText: clean,
        translatedText: result.translatedText,
        pinyin: result.pinyin,
        timestamp: DateTime.now(),
        engine: result.engine,
      );

      _entries = [entry, ..._entries];
      _isTranslating = false;
      notifyListeners();

      await _repository.saveHistory(_entries);

      final shouldSpeak = forceSpeak ?? _autoSpeak;
      if (shouldSpeak) {
        await speakEntry(entry);
      }
      return entry;
    } finally {
      if (_isTranslating) {
        _isTranslating = false;
        notifyListeners();
      }
    }
  }

  Future<ConversationEntry> triggerQuickPhrase(TradePhrase phrase) async {
    final srcText = _myLanguage.code == 'en' ? phrase.english : phrase.malay;
    final srcCode = _myLanguage.code == 'en' ? 'en' : 'ms';

    // If partner language is Chinese, instant zero-latency phrasebook;
    // otherwise dynamically translate the phrase into partnerLanguage!
    String translated = phrase.chinese;
    String? pinyin = phrase.pinyin;
    var engine = TranslationSourceEngine.phrasebook;

    if (_partnerLanguage.code == 'en') {
      translated = phrase.english;
      pinyin = null;
    } else if (_partnerLanguage.code == 'ms') {
      translated = phrase.malay;
      pinyin = null;
    } else if (_partnerLanguage.code != 'zh') {
      final res = await _repository.translate(
        phrase.english,
        sourceLanguage: AppLanguageCatalog.english,
        targetLanguage: _partnerLanguage,
      );
      translated = res.translatedText;
      pinyin = res.pinyin;
      engine = res.engine;
    }

    final entry = ConversationEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sourceLangCode: srcCode,
      targetLangCode: _partnerLanguage.code,
      speakerSlot: SpeakerSlot.myLanguage,
      sourceText: srcText,
      translatedText: translated,
      pinyin: pinyin,
      timestamp: DateTime.now(),
      engine: engine,
    );

    _entries = [entry, ..._entries];
    notifyListeners();
    await _repository.saveHistory(_entries);
    await _ttsService.speak(translated, language: _partnerLanguage);
    return entry;
  }

  Future<ConversationEntry> triggerBargainOffer(
    double rmbAmount, {
    int? quantity,
  }) async {
    final offer = ShenzhenPhraseCatalog.buildBargainOffer(
      rmbAmount,
      quantity: quantity,
    );
    final isEn = _myLanguage.code == 'en';
    final entry = ConversationEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sourceLangCode: isEn ? 'en' : 'ms',
      targetLangCode: 'zh',
      speakerSlot: SpeakerSlot.myLanguage,
      sourceText: isEn ? offer.english : offer.malay,
      translatedText: offer.chinese,
      pinyin: offer.pinyin,
      timestamp: DateTime.now(),
      engine: TranslationSourceEngine.phrasebook,
    );

    _entries = [entry, ..._entries];
    notifyListeners();
    await _repository.saveHistory(_entries);
    await _ttsService.speak(
      offer.chinese,
      language: AppLanguageCatalog.chinese,
    );
    return entry;
  }

  Future<void> speakEntry(ConversationEntry entry, {bool slow = false}) async {
    await _ttsService.speak(
      entry.translatedText,
      language: entry.targetLanguage,
      slow: slow,
    );
  }

  Future<void> stopSpeaking() => _ttsService.stop();

  Future<void> clearHistory() async {
    _entries = [];
    notifyListeners();
    await _repository.saveHistory(const []);
  }

  Future<bool> openAndroidTtsSettings() =>
      _systemSettingsService.openTtsSettings();

  Future<bool> openAndroidVoiceSettings() =>
      _systemSettingsService.openVoiceInputSettings();

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
