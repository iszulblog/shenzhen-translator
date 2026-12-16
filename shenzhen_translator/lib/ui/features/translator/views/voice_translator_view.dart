import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/app_language.dart';
import '../../../../domain/models/conversation_entry.dart';
import '../../../core/app_theme.dart';
import '../view_models/translator_view_model.dart';
import 'language_picker_sheet.dart';
import 'seller_fullscreen_dialog.dart';

class VoiceTranslatorView extends StatefulWidget {
  const VoiceTranslatorView({
    super.key,
    required this.viewModel,
    required this.onOpenOfflineSheet,
  });

  final TranslatorViewModel viewModel;
  final VoidCallback onOpenOfflineSheet;

  @override
  State<VoiceTranslatorView> createState() => _VoiceTranslatorViewState();
}

class _VoiceTranslatorViewState extends State<VoiceTranslatorView> {
  final TextEditingController _textController = TextEditingController();
  bool _showManualInput = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _openMyLanguagePicker() {
    final vm = widget.viewModel;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LanguagePickerSheet(
        viewModel: vm,
        title: 'Pilih Bahasa Anda (59 Bahasa)',
        selectedLanguage: vm.myLanguage,
        onSelected: vm.setMyLanguage,
      ),
    );
  }

  void _openPartnerLanguagePicker() {
    final vm = widget.viewModel;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LanguagePickerSheet(
        viewModel: vm,
        title: 'Pilih Bahasa Seller / Lawan (59 Bahasa)',
        selectedLanguage: vm.partnerLanguage,
        onSelected: vm.setPartnerLanguage,
      ),
    );
  }

  Future<void> _submitManualText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    FocusScope.of(context).unfocus();
    await widget.viewModel.translateAndSpeak(
      text,
      slot: widget.viewModel.manualInputSlot,
    );
  }

  void _openFullscreen(ConversationEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SellerFullscreenDialog(
          entry: entry,
          onSpeakNormal: () => widget.viewModel.speakEntry(entry),
          onSpeakSlow: () => widget.viewModel.speakEntry(entry, slow: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final myLang = vm.myLanguage;
    final partnerLang = vm.partnerLanguage;

    return Column(
      children: [
        // Dynamic Language Pair Bar (Supports Malay, English, Chinese & all 59 languages!)
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: _LanguageSelectorPill(
                  pillKey: const Key('select_my_language_btn'),
                  label: 'Bahasa Anda',
                  language: myLang,
                  isOfflineReady: vm.isLanguageDownloaded(myLang.code),
                  accentColor: AppTheme.buyerTeal,
                  onTap: _openMyLanguagePicker,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: IconButton(
                  key: const Key('swap_languages_btn'),
                  tooltip: 'Tukar Arah Bahasa',
                  onPressed: vm.swapLanguages,
                  icon: const Icon(Icons.swap_horiz_rounded),
                ),
              ),
              Expanded(
                child: _LanguageSelectorPill(
                  pillKey: const Key('select_partner_language_btn'),
                  label: 'Bahasa Lawan',
                  language: partnerLang,
                  isOfflineReady: vm.isLanguageDownloaded(partnerLang.code),
                  accentColor: AppTheme.sellerCrimson,
                  onTap: _openPartnerLanguagePicker,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Quick 1-Tap Malay / English toggle chip bar for fast switching in Shenzhen!
        if (myLang.code == 'ms' || myLang.code == 'en')
          Container(
            width: double.infinity,
            color: const Color(0xFFF1F5F9),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                const Text(
                  'Tukar Pantas:',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  key: const Key('quick_chip_ms'),
                  visualDensity: VisualDensity.compact,
                  label: const Text(
                    '🇲🇾 Melayu',
                    style: TextStyle(fontSize: 12),
                  ),
                  selected: myLang.code == 'ms',
                  onSelected: (_) =>
                      vm.setMyLanguage(AppLanguageCatalog.malay),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  key: const Key('quick_chip_en'),
                  visualDensity: VisualDensity.compact,
                  label: const Text(
                    '🇬🇧 English',
                    style: TextStyle(fontSize: 12),
                  ),
                  selected: myLang.code == 'en',
                  onSelected: (_) =>
                      vm.setMyLanguage(AppLanguageCatalog.english),
                ),
                const Spacer(),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: _openPartnerLanguagePicker,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 15),
                  label: const Text(
                    '+ Bahasa Lain',
                    style: TextStyle(fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),

        // Offline Download Prompt Banner if active language pair isn't downloaded yet
        if (!vm.isActivePairOfflineReady)
          Material(
            color: const Color(0xFFFEF3C7),
            child: InkWell(
              onTap: vm.isDownloadingModels
                  ? widget.onOpenOfflineSheet
                  : vm.downloadActivePairModels,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    if (vm.isDownloadingModels)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    else
                      const Icon(
                        Icons.download_for_offline_rounded,
                        color: Color(0xFFB45309),
                        size: 20,
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        vm.isDownloadingModels
                            ? (vm.downloadProgressMessage ??
                                  'Sedang memuat turun pek bahasa...')
                            : 'Tekan sini untuk muat turun pek offline ${myLang.name} & ${partnerLang.name} (~30MB/bahasa).',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFB45309),
                    ),
                  ],
                ),
              ),
            ),
          ),

        if (vm.errorBanner != null)
          Container(
            color: const Color(0xFFFEE2E2),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFFB91C1C),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    vm.errorBanner!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF991B1B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: vm.clearError,
                  icon: const Icon(Icons.close, size: 16),
                ),
              ],
            ),
          ),

        // Conversation List
        Expanded(
          child: vm.entries.isEmpty
              ? _EmptyConversationGuide(
                  myLanguage: myLang,
                  partnerLanguage: partnerLang,
                  onToggleManual: () {
                    setState(() => _showManualInput = true);
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                  itemCount: vm.entries.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = vm.entries[index];
                    return _ConversationCard(
                      entry: entry,
                      isLatest: index == 0,
                      onSpeakNormal: () => vm.speakEntry(entry),
                      onSpeakSlow: () => vm.speakEntry(entry, slow: true),
                      onFullscreen: () => _openFullscreen(entry),
                    );
                  },
                ),
        ),

        // Live Listening Overlay Panel
        if (vm.isListening)
          _LiveListeningPanel(
            spokenLanguage: vm.activeListeningSlot == SpeakerSlot.partnerLanguage
                ? partnerLang
                : myLang,
            targetLanguage: vm.activeListeningSlot == SpeakerSlot.partnerLanguage
                ? myLang
                : partnerLang,
            isPartnerSlot:
                vm.activeListeningSlot == SpeakerSlot.partnerLanguage,
            recognizedWords: vm.liveRecognizedWords,
            soundLevel: vm.soundLevel,
            onFinish: vm.finishListeningAndTranslate,
            onCancel: vm.cancelListening,
          ),

        // Collapsible Manual Input Bar
        if (_showManualInput && !vm.isListening)
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                ActionChip(
                  onPressed: vm.toggleManualSlot,
                  label: Text(
                    vm.manualInputSlot == SpeakerSlot.myLanguage
                        ? '${myLang.flag} → ${partnerLang.flag}'
                        : '${partnerLang.flag} → ${myLang.flag}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const Key('manual_translate_input'),
                    controller: _textController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitManualText(),
                    decoration: InputDecoration(
                      hintText: vm.manualInputSlot == SpeakerSlot.myLanguage
                          ? 'Taip ${myLang.name}...'
                          : 'Taip ${partnerLang.name}...',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  key: const Key('manual_translate_send_btn'),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.buyerTeal,
                  ),
                  onPressed: _submitManualText,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),

        // Bottom Dual Voice Control Deck (Dynamically adapts to ANY two languages!)
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    vm.isTranslating
                        ? '⏳ Sedang menterjemah...'
                        : vm.isSpeaking
                        ? '🔊 Sedang memainkan audio...'
                        : 'Tekan butang untuk mula bercakap:',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  TextButton.icon(
                    key: const Key('toggle_manual_input_btn'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () {
                      setState(() => _showManualInput = !_showManualInput);
                    },
                    icon: Icon(
                      _showManualInput
                          ? Icons.keyboard_hide_rounded
                          : Icons.keyboard_alt_outlined,
                      size: 17,
                    ),
                    label: Text(
                      _showManualInput ? 'Tutup Papan Kekunci' : 'Taip Teks',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _VoicePushButton(
                      buttonKey: const Key('speak_my_lang_btn'),
                      flag: myLang.flag,
                      title: myLang.partnerButtonLabel,
                      subtitle: '→ ${partnerLang.flag} ${partnerLang.name}',
                      color: AppTheme.buyerTeal,
                      isActive:
                          vm.isListening &&
                          vm.activeListeningSlot == SpeakerSlot.myLanguage,
                      onTap: () => vm.toggleVoiceCapture(SpeakerSlot.myLanguage),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _VoicePushButton(
                      buttonKey: const Key('speak_partner_lang_btn'),
                      flag: partnerLang.flag,
                      title: partnerLang.partnerButtonLabel,
                      subtitle: '→ ${myLang.flag} ${myLang.name}',
                      color: AppTheme.sellerCrimson,
                      isActive:
                          vm.isListening &&
                          vm.activeListeningSlot == SpeakerSlot.partnerLanguage,
                      onTap: () =>
                          vm.toggleVoiceCapture(SpeakerSlot.partnerLanguage),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguageSelectorPill extends StatelessWidget {
  const _LanguageSelectorPill({
    required this.pillKey,
    required this.label,
    required this.language,
    required this.isOfflineReady,
    required this.accentColor,
    required this.onTap,
  });

  final Key pillKey;
  final String label;
  final AppLanguage language;
  final bool isOfflineReady;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accentColor.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: pillKey,
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Text(language.flag, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          isOfflineReady
                              ? Icons.check_circle_rounded
                              : Icons.cloud_download_outlined,
                          size: 12,
                          color: isOfflineReady
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFD97706),
                        ),
                      ],
                    ),
                    Text(
                      language.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoicePushButton extends StatelessWidget {
  const _VoicePushButton({
    required this.buttonKey,
    required this.flag,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  final Key buttonKey;
  final String flag;
  final String title;
  final String subtitle;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? const Color(0xFF0F172A) : color,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: buttonKey,
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isActive ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$flag $title',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isActive ? 'Tekan: Selesai' : subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveListeningPanel extends StatelessWidget {
  const _LiveListeningPanel({
    required this.spokenLanguage,
    required this.targetLanguage,
    required this.isPartnerSlot,
    required this.recognizedWords,
    required this.soundLevel,
    required this.onFinish,
    required this.onCancel,
  });

  final AppLanguage spokenLanguage;
  final AppLanguage targetLanguage;
  final bool isPartnerSlot;
  final String recognizedWords;
  final double soundLevel;
  final VoidCallback onFinish;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final accent = isPartnerSlot ? AppTheme.sellerCrimson : AppTheme.buyerTeal;
    final normalizedBar = ((soundLevel + 2) / 12).clamp(0.15, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        border: Border(top: BorderSide(color: accent, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.graphic_eq_rounded, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Mendengar ${spokenLanguage.flag} ${spokenLanguage.name}...',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: accent,
                    fontSize: 13.5,
                  ),
                ),
              ),
              TextButton(onPressed: onCancel, child: const Text('Batal')),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: normalizedBar,
              minHeight: 6,
              color: accent,
              backgroundColor: accent.withValues(alpha: 0.16),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            recognizedWords.isEmpty ? 'Bercakap sekarang...' : recognizedWords,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: recognizedWords.isEmpty
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: accent),
              onPressed: onFinish,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text('Selesai & Terjemah → ${targetLanguage.name}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({
    required this.entry,
    required this.isLatest,
    required this.onSpeakNormal,
    required this.onSpeakSlow,
    required this.onFullscreen,
  });

  final ConversationEntry entry;
  final bool isLatest;
  final VoidCallback onSpeakNormal;
  final VoidCallback onSpeakSlow;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    final isMySlot = entry.speakerSlot == SpeakerSlot.myLanguage;
    final accent = isMySlot ? AppTheme.buyerTeal : AppTheme.sellerCrimson;
    final srcLang = entry.sourceLanguage;
    final dstLang = entry.targetLanguage;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLatest ? accent : const Color(0xFFE2E8F0),
          width: isLatest ? 2 : 1,
        ),
        boxShadow: isLatest
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${srcLang.flag} ${srcLang.name} → ${dstLang.flag} ${dstLang.name}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _engineLabel(entry.engine),
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.sourceText,
            style: const TextStyle(
              fontSize: 14.5,
              color: Color(0xFF475569),
              fontWeight: FontWeight.w500,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1),
          ),
          SelectableText(
            entry.translatedText,
            style: TextStyle(
              fontSize: isLatest ? 24 : 20,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          if (entry.pinyin != null && entry.pinyin!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              entry.pinyin!,
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF64748B),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: accent.withValues(alpha: 0.12),
                  foregroundColor: accent,
                ),
                onPressed: onSpeakNormal,
                icon: const Icon(Icons.volume_up_rounded, size: 18),
                label: Text('Audio (${dstLang.code.toUpperCase()})'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onSpeakSlow,
                icon: const Icon(Icons.slow_motion_video_rounded, size: 17),
                label: const Text('Perlahan'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onFullscreen,
                icon: const Icon(Icons.open_in_full_rounded, size: 16),
                label: const Text('Skrin Penuh'),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Salin Teks',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: entry.translatedText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Terjemahan disalin ke papan keratan!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _engineLabel(TranslationSourceEngine engine) => switch (engine) {
    TranslationSourceEngine.phrasebook => 'Frasa Tepat',
    TranslationSourceEngine.mlKitOffline => 'AI Offline',
    TranslationSourceEngine.offlineDictionary => 'Kamus Offline',
  };
}

class _EmptyConversationGuide extends StatelessWidget {
  const _EmptyConversationGuide({
    required this.myLanguage,
    required this.partnerLanguage,
    required this.onToggleManual,
  });

  final AppLanguage myLanguage;
  final AppLanguage partnerLanguage;
  final VoidCallback onToggleManual;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppTheme.buyerTealLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.translate_rounded,
                size: 40,
                color: AppTheme.buyerTeal,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${myLanguage.flag} ${myLanguage.name} ⇄ ${partnerLanguage.flag} ${partnerLanguage.name}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Tekan butang hijau di bawah untuk bercakap dalam bahasa anda.\n'
              '• Tekan butang merah untuk seller/rakan bercakap bahasa mereka.\n'
              '• Mahu tukar ke English atau mana-mana 59 bahasa lain? Tekan sahaja bar bahasa di atas & muat turun!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onToggleManual,
              icon: const Icon(Icons.keyboard_alt_outlined),
              label: const Text('Atau Taip Teks Secara Manual'),
            ),
          ],
        ),
      ),
    );
  }
}
