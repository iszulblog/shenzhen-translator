enum PhraseCategory {
  bargaining('Harga & Tawar', '💰'),
  wholesale('Borong & MOQ', '📦'),
  shipping('Gudang & Shipping', '🚚'),
  payment('Bayaran & WeChat', '📱'),
  quality('Kualiti & Spesifikasi', '🔧'),
  general('Asas & Arah', '👋');

  const PhraseCategory(this.label, this.emoji);
  final String label;
  final String emoji;
}

class TradePhrase {
  const TradePhrase({
    required this.category,
    required this.malay,
    required this.english,
    required this.chinese,
    required this.pinyin,
    this.keywords = const [],
  });

  final PhraseCategory category;
  final String malay;
  final String english;
  final String chinese;
  final String pinyin;
  final List<String> keywords;
}
