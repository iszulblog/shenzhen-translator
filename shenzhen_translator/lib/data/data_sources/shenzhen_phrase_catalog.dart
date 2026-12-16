import '../../domain/models/trade_phrase.dart';

class ShenzhenPhraseCatalog {
  static const List<TradePhrase> phrases = [
    // Harga & Tawar (Bargaining)
    TradePhrase(
      category: PhraseCategory.bargaining,
      malay: 'Berapa harga satu ini?',
      english: 'How much is one piece of this?',
      chinese: '这个多少钱一个？',
      pinyin: 'Zhège duōshǎo qián yī gè?',
      keywords: ['berapa harga', 'harga satu', 'how much', 'what is the price'],
    ),
    TradePhrase(
      category: PhraseCategory.bargaining,
      malay: 'Terlalu mahal, boleh kurang lagi tak?',
      english: 'Too expensive, can you make it cheaper?',
      chinese: '太贵了，可以便宜一点吗？',
      pinyin: 'Tài guì le, kěyǐ piányí yīdiǎn ma?',
      keywords: [
        'terlalu mahal',
        'boleh kurang',
        'murah sikit',
        'too expensive',
        'cheaper',
        'discount',
      ],
    ),
    TradePhrase(
      category: PhraseCategory.bargaining,
      malay: 'Harga paling kurang berapa boss?',
      english: 'Boss, what is your lowest best price?',
      chinese: '老板，最低多少钱？',
      pinyin: 'Lǎobǎn, zuìdī duōshǎo qián?',
      keywords: ['paling kurang', 'paling murah', 'best price', 'lowest price'],
    ),
    TradePhrase(
      category: PhraseCategory.bargaining,
      malay: 'Kalau saya beli banyak, berapa harga borong?',
      english: 'If I buy in bulk, what is the wholesale price?',
      chinese: '如果我买多，批发价多少钱？',
      pinyin: 'Rúguǒ wǒ mǎi duō, pīfājià duōshǎo qián?',
      keywords: ['beli banyak', 'harga borong', 'wholesale price', 'buy in bulk'],
    ),
    TradePhrase(
      category: PhraseCategory.bargaining,
      malay: 'Kedai sebelah bagi harga lagi murah.',
      english: 'The shop next door offered a lower price.',
      chinese: '隔壁店给的价格更便宜。',
      pinyin: 'Gébì diàn gěi de jiàgé gèng piányí.',
      keywords: ['kedai sebelah', 'next door'],
    ),
    TradePhrase(
      category: PhraseCategory.bargaining,
      malay: 'Bagi harga bagus, saya akan repeat order banyak.',
      english: 'Give me a good price and I will place repeat orders.',
      chinese: '给我好价格，我以后会长期拿货。',
      pinyin: 'Gěi wǒ hǎo jiàgé, wǒ yǐhòu huì chángqī ná huò.',
      keywords: ['repeat order', 'harga bagus', 'long term'],
    ),

    // Borong & MOQ (Wholesale)
    TradePhrase(
      category: PhraseCategory.wholesale,
      malay: 'Minimum order (MOQ) berapa biji?',
      english: 'What is the minimum order quantity (MOQ)?',
      chinese: '起订量是多少个？',
      pinyin: 'Qǐdìngliàng shì duōshǎo gè?',
      keywords: ['minimum order', 'moq'],
    ),
    TradePhrase(
      category: PhraseCategory.wholesale,
      malay: 'Boleh saya beli sampel satu unit dulu?',
      english: 'Can I buy one sample unit first?',
      chinese: '我可以先买一个样品吗？',
      pinyin: 'Wǒ kěyǐ xiān mǎi yī gè yàngpǐn ma?',
      keywords: ['beli sampel', 'sample', 'satu sampel'],
    ),
    TradePhrase(
      category: PhraseCategory.wholesale,
      malay: 'Ada ready stock sekarang tak?',
      english: 'Do you have ready stock right now?',
      chinese: '现在有现货吗？',
      pinyin: 'Xiànzài yǒu xiànhuò ma?',
      keywords: ['ready stock', 'ada stok', 'in stock'],
    ),
    TradePhrase(
      category: PhraseCategory.wholesale,
      malay: 'Boleh campur warna dan model dalam satu order?',
      english: 'Can I mix different colors and models in one order?',
      chinese: '可以混批不同颜色和型号吗？',
      pinyin: 'Kěyǐ hùnpī bùtóng yánsè hé xínghào ma?',
      keywords: ['campur warna', 'campur model', 'mix color', 'mix model'],
    ),
    TradePhrase(
      category: PhraseCategory.wholesale,
      malay: 'Satu kotak karton ada berapa unit?',
      english: 'How many units are packed in one carton?',
      chinese: '一箱装多少个？',
      pinyin: 'Yī xiāng zhuāng duōshǎo gè?',
      keywords: ['satu kotak', 'satu karton', 'one carton'],
    ),
    TradePhrase(
      category: PhraseCategory.wholesale,
      malay: 'Berapa hari siap kalau tempah kilang?',
      english: 'How many days is the production lead time?',
      chinese: '订货要几天才能做好？',
      pinyin: 'Dìnghuò yào jǐ tiān cáinéng zuò hǎo?',
      keywords: ['berapa hari siap', 'lead time', 'production time'],
    ),
    TradePhrase(
      category: PhraseCategory.wholesale,
      malay: 'Boleh letak jenama / logo saya sendiri (OEM)?',
      english: 'Can you print my own custom brand logo (OEM)?',
      chinese: '可以贴我自己的品牌标志吗？',
      pinyin: 'Kěyǐ tiē wǒ zìjǐ de pínpái biāozhì ma?',
      keywords: ['letak jenama', 'logo sendiri', 'custom logo', 'oem'],
    ),

    // Gudang & Shipping
    TradePhrase(
      category: PhraseCategory.shipping,
      malay: 'Boleh hantar ke gudang forwarder saya di Shenzhen?',
      english: 'Can you ship to my freight forwarder warehouse in Shenzhen?',
      chinese: '可以发到我在深圳的货代仓库吗？',
      pinyin: 'Kěyǐ fā dào wǒ zài Shēnzhèn de huòdài cāngkù ma?',
      keywords: ['gudang forwarder', 'gudang shenzhen', 'shenzhen warehouse'],
    ),
    TradePhrase(
      category: PhraseCategory.shipping,
      malay: 'Boleh hantar ke gudang saya di Guangzhou?',
      english: 'Can you ship to my warehouse in Guangzhou?',
      chinese: '可以寄到我在广州的仓库吗？',
      pinyin: 'Kěyǐ jì dào wǒ zài Guǎngzhōu de cāngkù ma?',
      keywords: ['gudang guangzhou', 'guangzhou warehouse'],
    ),
    TradePhrase(
      category: PhraseCategory.shipping,
      malay: 'Kos penghantaran ke gudang termasuk sekali (free shipping)?',
      english: 'Is delivery to the warehouse free of charge?',
      chinese: '发到仓库包邮吗？',
      pinyin: 'Fā dào cāngkù bāoyóu ma?',
      keywords: ['kos penghantaran', 'free shipping', 'free delivery'],
    ),
    TradePhrase(
      category: PhraseCategory.shipping,
      malay: 'Berapa berat dan saiz satu karton?',
      english: 'What is the weight and dimension of one carton?',
      chinese: '一箱的重量和尺寸是多少？',
      pinyin: 'Yī xiāng de zhòngliàng hé chǐcùn shì duōshǎo?',
      keywords: ['berat karton', 'saiz karton', 'carton weight'],
    ),
    TradePhrase(
      category: PhraseCategory.shipping,
      malay: 'Barang ini ada bateri di dalam tak?',
      english: 'Does this product contain an internal battery?',
      chinese: '这个产品里面带电池吗？',
      pinyin: 'Zhège chǎnpǐn lǐmiàn dài diànchí ma?',
      keywords: ['ada bateri', 'battery inside'],
    ),
    TradePhrase(
      category: PhraseCategory.shipping,
      malay: 'Tolong tulis shipping mark saya di luar kotak.',
      english: 'Please write my shipping mark on the outer carton.',
      chinese: '请在箱子外面写上我的唛头。',
      pinyin: 'Qǐng zài xiāngzi wàimiàn xiě shàng wǒ de màitóu.',
      keywords: ['shipping mark', 'tulis kod kotak'],
    ),

    // Bayaran & WeChat
    TradePhrase(
      category: PhraseCategory.payment,
      malay: 'Boleh bayar guna Alipay atau WeChat Pay?',
      english: 'Can I pay with Alipay or WeChat Pay?',
      chinese: '可以用支付宝或者微信支付吗？',
      pinyin: 'Kěyǐ yòng Zhīfùbǎo huòzhě Wēixìn zhīfù ma?',
      keywords: ['alipay', 'wechat pay'],
    ),
    TradePhrase(
      category: PhraseCategory.payment,
      malay: 'Saya bayar tunai (cash RMB) boleh?',
      english: 'Can I pay in RMB cash?',
      chinese: '我付人民币现金可以吗？',
      pinyin: 'Wǒ fù Rénmínbì xiànjīn kěyǐ ma?',
      keywords: ['bayar tunai', 'pay cash', 'rmb cash'],
    ),
    TradePhrase(
      category: PhraseCategory.payment,
      malay: 'Boleh tambah WeChat? Senang saya order lagi nanti.',
      english: 'Can I add your WeChat for future orders?',
      chinese: '可以加个微信吗？方便以后拿货。',
      pinyin: 'Kěyǐ jiā gè Wēixìn ma? Fāngbiàn yǐhòu ná huò.',
      keywords: ['tambah wechat', 'add wechat'],
    ),
    TradePhrase(
      category: PhraseCategory.payment,
      malay: 'Tolong bagi kad nama dan katalog harga.',
      english: 'Please give me your business card and price catalog.',
      chinese: '请给我一张名片和产品报价单。',
      pinyin: 'Qǐng gěi wǒ yī zhāng míngpiàn hé chǎnpǐn bàojiàdān.',
      keywords: ['kad nama', 'business card', 'katalog', 'catalog'],
    ),
    TradePhrase(
      category: PhraseCategory.payment,
      malay: 'Tolong tulis resit rasmi untuk saya.',
      english: 'Please write an official receipt for me.',
      chinese: '请帮我开一张收据。',
      pinyin: 'Qǐng bāng wǒ kāi yī zhāng shōujù.',
      keywords: ['resit', 'invois', 'receipt', 'invoice'],
    ),

    // Kualiti & Spesifikasi
    TradePhrase(
      category: PhraseCategory.quality,
      malay: 'Boleh buka dan cuba (test) barang ini sekarang?',
      english: 'Can we open and test this item right now?',
      chinese: '现在可以拆开试用一下吗？',
      pinyin: 'Xiànzài kěyǐ chāikāi shìyòng yīxià ma?',
      keywords: ['buka dan cuba', 'boleh test', 'test this'],
    ),
    TradePhrase(
      category: PhraseCategory.quality,
      malay: 'Ini kualiti gred paling tinggi atau gred biasa?',
      english: 'Is this top-grade quality or standard grade?',
      chinese: '这是最高品质还是普通品质？',
      pinyin: 'Zhè shì zuìgāo pǐnzhì háishì pǔtōng pǐnzhì?',
      keywords: ['kualiti gred', 'top grade', 'high quality'],
    ),
    TradePhrase(
      category: PhraseCategory.quality,
      malay: 'Palam (plug) ini boleh guna di Malaysia (UK 3-pin / 220V)?',
      english: 'Do you have a UK 3-pin 220V plug for Malaysia?',
      chinese: '这个插头有英规三脚插吗（马来西亚用）？',
      pinyin: 'Zhège chātóu yǒu Yīngguī sānjiǎochā ma (Mǎláixīyà yòng)?',
      keywords: ['plug malaysia', '3 pin', 'uk plug'],
    ),
    TradePhrase(
      category: PhraseCategory.quality,
      malay: 'Kalau barang sampai rosak, boleh tukar atau ada waranti?',
      english: 'Is there warranty or replacement if defective?',
      chinese: '如果有坏的，可以退换或者保修吗？',
      pinyin: 'Rúguǒ yǒu huài de, kěyǐ tuìhuàn huòzhě bǎoxiū ma?',
      keywords: ['waranti', 'barang rosak', 'warranty', 'defective'],
    ),
    TradePhrase(
      category: PhraseCategory.quality,
      malay: 'Ada manual atau tetapan bahasa Inggeris tak?',
      english: 'Does it have an English manual or English menu?',
      chinese: '有英文说明书或者英文界面吗？',
      pinyin: 'Yǒu Yīngwén shuōmíngshū huòzhě Yīngwén jièmiàn ma?',
      keywords: ['bahasa inggeris', 'english manual', 'english menu'],
    ),

    // Asas & Arah
    TradePhrase(
      category: PhraseCategory.general,
      malay: 'Helo boss, saya pembeli dari Malaysia.',
      english: 'Hello boss, I am a buyer from Malaysia.',
      chinese: '老板你好，我是马来西亚来的买家。',
      pinyin: 'Lǎobǎn nǐ hǎo, wǒ shì Mǎláixīyà lái de mǎijiā.',
      keywords: ['pembeli dari malaysia', 'buyer from malaysia', 'helo boss'],
    ),
    TradePhrase(
      category: PhraseCategory.general,
      malay: 'Saya tengok-tengok dulu, nanti saya datang semula.',
      english: 'I will take a look first and come back shortly.',
      chinese: '我先看看，等一下再过来。',
      pinyin: 'Wǒ xiān kànkan, děng yīxià zài guòlái.',
      keywords: ['tengok dulu', 'come back later'],
    ),
    TradePhrase(
      category: PhraseCategory.general,
      malay: 'Terima kasih banyak boss!',
      english: 'Thank you very much, boss!',
      chinese: '非常感谢老板！',
      pinyin: 'Fēicháng gǎnxiè lǎobǎn!',
      keywords: ['terima kasih', 'thank you'],
    ),
    TradePhrase(
      category: PhraseCategory.general,
      malay: 'Di mana tandas?',
      english: 'Where is the restroom?',
      chinese: '请问洗手间在哪里？',
      pinyin: 'Qǐngwèn xǐshǒujiān zài nǎlǐ?',
      keywords: ['tandas', 'toilet', 'restroom'],
    ),
  ];

  static String? textForPhrase(TradePhrase phrase, String langCode) {
    return switch (langCode) {
      'ms' => phrase.malay,
      'en' => phrase.english,
      'zh' => phrase.chinese,
      _ => null,
    };
  }

  static String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s\u4e00-\u9fff]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Finds an exact phrase match between any two of {ms, en, zh}.
  static ({String text, String? pinyin})? findExactPairMatch(
    String input, {
    required String sourceLangCode,
    required String targetLangCode,
  }) {
    final normalized = _normalize(input);
    if (normalized.isEmpty) return null;

    for (final phrase in phrases) {
      final srcText = textForPhrase(phrase, sourceLangCode);
      final dstText = textForPhrase(phrase, targetLangCode);
      if (srcText == null || dstText == null) continue;

      if (_normalize(srcText) == normalized) {
        return (
          text: dstText,
          pinyin: (targetLangCode == 'zh' || sourceLangCode == 'zh')
              ? phrase.pinyin
              : null,
        );
      }
    }
    return null;
  }

  /// Zero-download emergency offline fallback before a language's ~30MB ML Kit pack is downloaded.
  static ({String text, String? pinyin}) fallbackTranslate(
    String input, {
    required String sourceLangCode,
    required String targetLangCode,
    required String targetLangName,
  }) {
    final normalized = _normalize(input);
    if (normalized.isEmpty) {
      return (text: '', pinyin: null);
    }

    // Check curated phrase keywords if source & target are within {ms, en, zh}
    for (final phrase in phrases) {
      final dstText = textForPhrase(phrase, targetLangCode);
      if (dstText == null) break;

      if (sourceLangCode == 'ms' || sourceLangCode == 'en') {
        for (final kw in phrase.keywords) {
          if (normalized == kw ||
              (normalized.length <= 36 && normalized.contains(kw))) {
            return (
              text: dstText,
              pinyin: targetLangCode == 'zh' ? phrase.pinyin : null,
            );
          }
        }
      } else if (sourceLangCode == 'zh') {
        final cleanZh = _normalize(phrase.chinese);
        if (normalized.contains(cleanZh) || cleanZh.contains(normalized)) {
          return (text: dstText, pinyin: phrase.pinyin);
        }
      }
    }

    // Number bargaining pattern -> Chinese
    if (targetLangCode == 'zh' &&
        (sourceLangCode == 'ms' || sourceLangCode == 'en')) {
      final numberMatch = RegExp(r'\b(\d+)\b').firstMatch(normalized);
      if (numberMatch != null &&
          (normalized.contains('boleh') ||
              normalized.contains('kurang') ||
              normalized.contains('murah') ||
              normalized.contains('harga') ||
              normalized.contains('can') ||
              normalized.contains('price') ||
              normalized.contains('ok'))) {
        final numStr = numberMatch.group(1)!;
        return (
          text: '$numStr 块钱可以吗？',
          pinyin: '$numStr kuài qián kěyǐ ma?',
        );
      }
    }

    return (
      text:
          '$input — [Sila muat turun pek bahasa "$targetLangName" dalam menu Bahasa Offline di atas]',
      pinyin: null,
    );
  }

  /// Formats an RMB price counter-offer in natural spoken Mandarin for sellers.
  static ({String chinese, String pinyin, String malay, String english})
  buildBargainOffer(double rmbAmount, {int? quantity}) {
    final formatted = rmbAmount == rmbAmount.roundToDouble()
        ? rmbAmount.toInt().toString()
        : rmbAmount.toStringAsFixed(1);
    if (quantity != null && quantity > 1) {
      return (
        chinese: '老板，我拿 $quantity 个，一个 $formatted 块钱可以吗？',
        pinyin:
            'Lǎobǎn, wǒ ná $quantity gè, yī gè $formatted kuài qián kěyǐ ma?',
        malay: 'Boss, saya ambil $quantity unit, satu ¥$formatted boleh tak?',
        english: 'Boss, if I take $quantity pcs, can you do ¥$formatted each?',
      );
    }
    return (
      chinese: '老板，$formatted 块钱可以吗？',
      pinyin: 'Lǎobǎn, $formatted kuài qián kěyǐ ma?',
      malay: 'Boss, harga ¥$formatted boleh tak?',
      english: 'Boss, is ¥$formatted okay?',
    );
  }
}
