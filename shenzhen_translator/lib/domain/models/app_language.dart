import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class AppLanguage {
  const AppLanguage({
    required this.mlKitLanguage,
    required this.code,
    required this.name,
    required this.flag,
    required this.partnerButtonLabel,
    this.isFeatured = false,
    this.sttCandidates = const [],
    this.ttsCandidates = const [],
  });

  final TranslateLanguage mlKitLanguage;
  final String code;
  final String name;
  final String flag;
  final String partnerButtonLabel;
  final bool isFeatured;
  final List<String> sttCandidates;
  final List<String> ttsCandidates;

  List<String> get effectiveSttCandidates =>
      sttCandidates.isNotEmpty ? sttCandidates : [code];

  List<String> get effectiveTtsCandidates =>
      ttsCandidates.isNotEmpty ? ttsCandidates : [code];
}

class AppLanguageCatalog {
  static final List<AppLanguage> allLanguages = _buildCatalog();

  static AppLanguage byCode(String code) {
    return allLanguages.firstWhere(
      (lang) => lang.code == code,
      orElse: () => malay,
    );
  }

  static AppLanguage get malay => byCode('ms');
  static AppLanguage get english => byCode('en');
  static AppLanguage get chinese => byCode('zh');

  static List<AppLanguage> _buildCatalog() {
    final items = TranslateLanguage.values.map(_fromMlKit).toList();
    items.sort((a, b) {
      if (a.isFeatured != b.isFeatured) {
        return a.isFeatured ? -1 : 1;
      }
      if (a.isFeatured && b.isFeatured) {
        return _featuredOrder.indexOf(a.code).compareTo(
          _featuredOrder.indexOf(b.code),
        );
      }
      return a.name.compareTo(b.name);
    });
    return items;
  }

  static const List<String> _featuredOrder = [
    'ms',
    'en',
    'zh',
    'id',
    'ja',
    'ko',
    'th',
    'vi',
    'ar',
    'ta',
    'hi',
    'tl',
  ];

  static AppLanguage _fromMlKit(TranslateLanguage lang) {
    final code = lang.bcpCode;
    final meta = _metadata[code];
    if (meta != null) {
      return AppLanguage(
        mlKitLanguage: lang,
        code: code,
        name: meta.name,
        flag: meta.flag,
        partnerButtonLabel: meta.partnerPrompt,
        isFeatured: _featuredOrder.contains(code),
        sttCandidates: meta.stt,
        ttsCandidates: meta.tts,
      );
    }

    final rawName = lang.name;
    final capitalized =
        rawName[0].toUpperCase() + rawName.substring(1).toLowerCase();
    return AppLanguage(
      mlKitLanguage: lang,
      code: code,
      name: capitalized,
      flag: '🌐',
      partnerButtonLabel: 'Speak $capitalized',
      isFeatured: false,
      sttCandidates: [code],
      ttsCandidates: [code],
    );
  }

  static const Map<
    String,
    ({
      String name,
      String flag,
      String partnerPrompt,
      List<String> stt,
      List<String> tts,
    })
  > _metadata = {
    'ms': (
      name: 'Bahasa Melayu',
      flag: '🇲🇾',
      partnerPrompt: 'Cakap Melayu',
      stt: ['ms_MY', 'ms-MY', 'ms', 'id_ID', 'id-ID'],
      tts: ['ms-MY', 'ms', 'id-ID'],
    ),
    'en': (
      name: 'English',
      flag: '🇬🇧',
      partnerPrompt: 'Speak English',
      stt: ['en_US', 'en-US', 'en_GB', 'en-GB', 'en_MY', 'en'],
      tts: ['en-US', 'en-GB', 'en'],
    ),
    'zh': (
      name: '中文 (Mandarin)',
      flag: '🇨🇳',
      partnerPrompt: '卖家说中文',
      stt: ['cmn_Hans_CN', 'cmn-Hans-CN', 'zh_CN', 'zh-CN', 'zh_SG', 'zh'],
      tts: ['zh-CN', 'cmn-Hans-CN', 'zh-SG', 'zh-TW', 'zh'],
    ),
    'id': (
      name: 'Bahasa Indonesia',
      flag: '🇮🇩',
      partnerPrompt: 'Bicara Indonesia',
      stt: ['id_ID', 'id-ID', 'id'],
      tts: ['id-ID', 'id'],
    ),
    'ja': (
      name: '日本語 (Jepun)',
      flag: '🇯🇵',
      partnerPrompt: '日本語で話す',
      stt: ['ja_JP', 'ja-JP', 'ja'],
      tts: ['ja-JP', 'ja'],
    ),
    'ko': (
      name: '한국어 (Korea)',
      flag: '🇰🇷',
      partnerPrompt: '한국어로 말하기',
      stt: ['ko_KR', 'ko-KR', 'ko'],
      tts: ['ko-KR', 'ko'],
    ),
    'th': (
      name: 'ภาษาไทย (Thai)',
      flag: '🇹🇭',
      partnerPrompt: 'พูดภาษาไทย',
      stt: ['th_TH', 'th-TH', 'th'],
      tts: ['th-TH', 'th'],
    ),
    'vi': (
      name: 'Tiếng Việt (Vietnam)',
      flag: '🇻🇳',
      partnerPrompt: 'Nói tiếng Việt',
      stt: ['vi_VN', 'vi-VN', 'vi'],
      tts: ['vi-VN', 'vi'],
    ),
    'ar': (
      name: 'العربية (Arab)',
      flag: '🇸🇦',
      partnerPrompt: 'تحدث بالعربية',
      stt: ['ar_SA', 'ar-SA', 'ar_AE', 'ar'],
      tts: ['ar-SA', 'ar'],
    ),
    'ta': (
      name: 'தமிழ் (Tamil)',
      flag: '🇮🇳',
      partnerPrompt: 'தமிழில் பேசுங்கள்',
      stt: ['ta_MY', 'ta-MY', 'ta_IN', 'ta-IN', 'ta_SG', 'ta'],
      tts: ['ta-IN', 'ta-MY', 'ta'],
    ),
    'hi': (
      name: 'हिन्दी (Hindi)',
      flag: '🇮🇳',
      partnerPrompt: 'हिन्दी में बोलें',
      stt: ['hi_IN', 'hi-IN', 'hi'],
      tts: ['hi-IN', 'hi'],
    ),
    'tl': (
      name: 'Tagalog (Filipino)',
      flag: '🇵🇭',
      partnerPrompt: 'Magsalita ng Tagalog',
      stt: ['fil_PH', 'fil-PH', 'tl_PH', 'tl'],
      tts: ['fil-PH', 'tl-PH', 'tl'],
    ),
    'es': (
      name: 'Español (Sepanyol)',
      flag: '🇪🇸',
      partnerPrompt: 'Hablar Español',
      stt: ['es_ES', 'es-ES', 'es_US', 'es'],
      tts: ['es-ES', 'es-US', 'es'],
    ),
    'fr': (
      name: 'Français (Perancis)',
      flag: '🇫🇷',
      partnerPrompt: 'Parler Français',
      stt: ['fr_FR', 'fr-FR', 'fr'],
      tts: ['fr-FR', 'fr'],
    ),
    'de': (
      name: 'Deutsch (Jerman)',
      flag: '🇩🇪',
      partnerPrompt: 'Deutsch sprechen',
      stt: ['de_DE', 'de-DE', 'de'],
      tts: ['de-DE', 'de'],
    ),
    'ru': (
      name: 'Русский (Rusia)',
      flag: '🇷🇺',
      partnerPrompt: 'Говорить по-русски',
      stt: ['ru_RU', 'ru-RU', 'ru'],
      tts: ['ru-RU', 'ru'],
    ),
    'tr': (
      name: 'Türkçe (Turki)',
      flag: '🇹🇷',
      partnerPrompt: 'Türkçe konuş',
      stt: ['tr_TR', 'tr-TR', 'tr'],
      tts: ['tr-TR', 'tr'],
    ),
    'it': (
      name: 'Italiano (Itali)',
      flag: '🇮🇹',
      partnerPrompt: 'Parla Italiano',
      stt: ['it_IT', 'it-IT', 'it'],
      tts: ['it-IT', 'it'],
    ),
    'pt': (
      name: 'Português (Portugis)',
      flag: '🇵🇹',
      partnerPrompt: 'Falar Português',
      stt: ['pt_BR', 'pt-BR', 'pt_PT', 'pt'],
      tts: ['pt-BR', 'pt-PT', 'pt'],
    ),
    'nl': (
      name: 'Nederlands (Belanda)',
      flag: '🇳🇱',
      partnerPrompt: 'Spreek Nederlands',
      stt: ['nl_NL', 'nl-NL', 'nl'],
      tts: ['nl-NL', 'nl'],
    ),
    'bn': (
      name: 'বাংলা (Bengali)',
      flag: '🇧🇩',
      partnerPrompt: 'বাংলায় বলুন',
      stt: ['bn_BD', 'bn-BD', 'bn_IN', 'bn'],
      tts: ['bn-BD', 'bn-IN', 'bn'],
    ),
    'ur': (
      name: 'اردو (Urdu)',
      flag: '🇵🇰',
      partnerPrompt: 'اردو میں بولیں',
      stt: ['ur_PK', 'ur-PK', 'ur'],
      tts: ['ur-PK', 'ur'],
    ),
    'fa': (
      name: 'فارسی (Parsi)',
      flag: '🇮🇷',
      partnerPrompt: 'فارسی صحبت کنید',
      stt: ['fa_IR', 'fa-IR', 'fa'],
      tts: ['fa-IR', 'fa'],
    ),
    'pl': (
      name: 'Polski (Poland)',
      flag: '🇵🇱',
      partnerPrompt: 'Mów po polsku',
      stt: ['pl_PL', 'pl-PL', 'pl'],
      tts: ['pl-PL', 'pl'],
    ),
  };
}
