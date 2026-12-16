import 'app_language.dart';

enum SpeakerSlot { myLanguage, partnerLanguage }

enum TranslationSourceEngine {
  phrasebook,
  mlKitOffline,
  offlineDictionary,
}

class TranslationResult {
  const TranslationResult({
    required this.translatedText,
    required this.engine,
    this.pinyin,
  });

  final String translatedText;
  final String? pinyin;
  final TranslationSourceEngine engine;
}

class ConversationEntry {
  const ConversationEntry({
    required this.id,
    required this.sourceLangCode,
    required this.targetLangCode,
    required this.sourceText,
    required this.translatedText,
    required this.timestamp,
    required this.engine,
    this.speakerSlot = SpeakerSlot.myLanguage,
    this.pinyin,
  });

  final String id;
  final String sourceLangCode;
  final String targetLangCode;
  final SpeakerSlot speakerSlot;
  final String sourceText;
  final String translatedText;
  final String? pinyin;
  final DateTime timestamp;
  final TranslationSourceEngine engine;

  AppLanguage get sourceLanguage => AppLanguageCatalog.byCode(sourceLangCode);
  AppLanguage get targetLanguage => AppLanguageCatalog.byCode(targetLangCode);

  Map<String, Object?> toJson() => {
    'id': id,
    'sourceLangCode': sourceLangCode,
    'targetLangCode': targetLangCode,
    'speakerSlot': speakerSlot.name,
    'sourceText': sourceText,
    'translatedText': translatedText,
    'pinyin': pinyin,
    'timestamp': timestamp.toIso8601String(),
    'engine': engine.name,
  };

  factory ConversationEntry.fromJson(Map<String, Object?> json) {
    // Support legacy v1 direction field seamlessly
    final legacyDirection = json['direction'] as String?;
    final fallbackSource = legacyDirection == 'zhToMs' ? 'zh' : 'ms';
    final fallbackTarget = legacyDirection == 'zhToMs' ? 'ms' : 'zh';
    final fallbackSlot = legacyDirection == 'zhToMs'
        ? SpeakerSlot.partnerLanguage
        : SpeakerSlot.myLanguage;

    final slotName = json['speakerSlot'] as String?;
    final engineName = json['engine'] as String? ?? 'mlKitOffline';

    return ConversationEntry(
      id:
          json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      sourceLangCode: json['sourceLangCode'] as String? ?? fallbackSource,
      targetLangCode: json['targetLangCode'] as String? ?? fallbackTarget,
      speakerSlot: slotName != null
          ? SpeakerSlot.values.firstWhere(
              (e) => e.name == slotName,
              orElse: () => fallbackSlot,
            )
          : fallbackSlot,
      sourceText: json['sourceText'] as String? ?? '',
      translatedText: json['translatedText'] as String? ?? '',
      pinyin: json['pinyin'] as String?,
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      engine: TranslationSourceEngine.values.firstWhere(
        (e) => e.name == engineName,
        orElse: () => TranslationSourceEngine.mlKitOffline,
      ),
    );
  }
}
