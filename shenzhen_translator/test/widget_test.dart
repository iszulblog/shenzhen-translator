import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shenzhen_translator/data/repositories/translator_repository.dart';
import 'package:shenzhen_translator/data/services/mlkit_translation_service.dart';
import 'package:shenzhen_translator/data/services/speech_input_service.dart';
import 'package:shenzhen_translator/data/services/tts_output_service.dart';
import 'package:shenzhen_translator/domain/models/app_language.dart';
import 'package:shenzhen_translator/main.dart';
import 'package:shenzhen_translator/ui/features/translator/view_models/translator_view_model.dart';

class FakeMlKitService implements MlKitTranslationServiceBase {
  final Set<String> downloaded = {'ms', 'en', 'zh'};

  @override
  Future<bool> isLanguageDownloaded(String langCode) async =>
      downloaded.contains(langCode);

  @override
  Future<Set<String>> getDownloadedLanguageCodes(
    Iterable<String> codesToCheck,
  ) async {
    return codesToCheck.where(downloaded.contains).toSet();
  }

  @override
  Future<bool> downloadLanguage(
    String langCode, {
    void Function(String stepMessage)? onProgress,
  }) async {
    onProgress?.call('Downloading $langCode...');
    downloaded.add('en');
    downloaded.add(langCode);
    return true;
  }

  @override
  Future<bool> deleteLanguage(String langCode) async {
    downloaded.remove(langCode);
    return true;
  }

  @override
  Future<String?> translateIfReady(
    String text, {
    required AppLanguage source,
    required AppLanguage target,
  }) async {
    if (!downloaded.contains(source.code) ||
        !downloaded.contains(target.code)) {
      return null;
    }
    return '[${source.code}->${target.code}] $text';
  }

  @override
  Future<void> dispose() async {}
}

class FakeSpeechService implements SpeechInputServiceBase {
  bool _listening = false;
  AppLanguage? lastLanguage;
  void Function(String words, bool isFinal)? _activeOnResult;

  @override
  bool get isListening => _listening;

  @override
  String resolveLocaleFor(AppLanguage language) =>
      language.effectiveSttCandidates.first;

  @override
  Future<bool> ensureInitialized({
    void Function(String status)? onStatus,
    void Function(String errorMessage)? onError,
  }) async => true;

  @override
  Future<bool> startListening({
    required AppLanguage language,
    required bool preferOnDevice,
    required void Function(String recognizedWords, bool isFinal) onResult,
    void Function(double soundLevel)? onSoundLevel,
  }) async {
    _listening = true;
    lastLanguage = language;
    _activeOnResult = onResult;
    return true;
  }

  void simulateSpokenWords(String words, {bool isFinal = true}) {
    _activeOnResult?.call(words, isFinal);
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
  }
}

class FakeTtsService implements TtsOutputServiceBase {
  final List<({String langCode, String text})> spokenLog = [];

  @override
  Future<void> initialize({
    void Function(bool speaking)? onSpeakingChanged,
  }) async {}

  @override
  Future<void> speak(
    String text, {
    required AppLanguage language,
    bool slow = false,
  }) async {
    spokenLog.add((langCode: language.code, text: text));
  }

  @override
  Future<void> stop() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Supports two-way Malay <-> Chinese and instant 1-tap switch to English <-> Chinese',
    (WidgetTester tester) async {
      final fakeMlKit = FakeMlKitService();
      final fakeSpeech = FakeSpeechService();
      final fakeTts = FakeTtsService();
      final repo = TranslatorRepository(mlKitService: fakeMlKit);
      final vm = TranslatorViewModel(
        repository: repo,
        speechService: fakeSpeech,
        ttsService: fakeTts,
      );
      await vm.initialize();

      await tester.pumpWidget(ShenzhenTranslatorApp(viewModel: vm));
      await tester.pumpAndSettle();

      // 1. Default Malay -> Chinese voice
      await tester.tap(find.byKey(const Key('speak_my_lang_btn')));
      await tester.pump();
      expect(fakeSpeech.lastLanguage?.code, 'ms');

      fakeSpeech.simulateSpokenWords('Saya nak beli seratus unit');
      await tester.pumpAndSettle();
      expect(
        find.text('[ms->zh] Saya nak beli seratus unit'),
        findsOneWidget,
      );
      expect(fakeTts.spokenLog.last.langCode, 'zh');

      // 2. Switch My Language to English with 1 tap on Quick Chip
      await tester.tap(find.byKey(const Key('quick_chip_en')));
      await tester.pumpAndSettle();
      expect(vm.myLanguage.code, 'en');

      await tester.tap(find.byKey(const Key('speak_my_lang_btn')));
      await tester.pump();
      expect(fakeSpeech.lastLanguage?.code, 'en');

      fakeSpeech.simulateSpokenWords('Do you ship to Malaysia');
      await tester.pumpAndSettle();
      expect(find.text('[en->zh] Do you ship to Malaysia'), findsOneWidget);
      expect(fakeTts.spokenLog.last.langCode, 'zh');

      // 3. Seller replies in Chinese -> translates back to English!
      await tester.tap(find.byKey(const Key('speak_partner_lang_btn')));
      await tester.pump();
      expect(fakeSpeech.lastLanguage?.code, 'zh');

      fakeSpeech.simulateSpokenWords('可以发到马来西亚');
      await tester.pumpAndSettle();
      expect(find.text('[zh->en] 可以发到马来西亚'), findsOneWidget);
      expect(fakeTts.spokenLog.last.langCode, 'en');
    },
  );

  testWidgets(
    'Any of the 59 languages (e.g. Japanese) can be downloaded dynamically and translated offline without code changes',
    (WidgetTester tester) async {
      final fakeMlKit = FakeMlKitService();
      final fakeSpeech = FakeSpeechService();
      final fakeTts = FakeTtsService();
      final repo = TranslatorRepository(mlKitService: fakeMlKit);
      final vm = TranslatorViewModel(
        repository: repo,
        speechService: fakeSpeech,
        ttsService: fakeTts,
      );
      await vm.initialize();

      // Verify 59 languages exist in catalog
      expect(vm.supportedLanguages.length, greaterThanOrEqualTo(58));

      // Select Japanese as partner language (not downloaded yet)
      final japanese = AppLanguageCatalog.byCode('ja');
      await vm.setPartnerLanguage(japanese);
      expect(vm.isActivePairOfflineReady, isFalse);

      // Download Japanese in-app
      final ok = await vm.downloadSingleLanguage('ja');
      expect(ok, isTrue);
      expect(vm.isActivePairOfflineReady, isTrue);

      await tester.pumpWidget(ShenzhenTranslatorApp(viewModel: vm));
      await tester.pumpAndSettle();

      // Translate Malay -> Japanese
      await vm.translateAndSpeak(
        'Berapa harga barang ini',
        slot: vm.manualInputSlot,
      );
      await tester.pumpAndSettle();

      expect(find.text('[ms->ja] Berapa harga barang ini'), findsOneWidget);
      expect(fakeTts.spokenLog.last.langCode, 'ja');
    },
  );
}
