import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../view_models/translator_view_model.dart';
import 'language_picker_sheet.dart';

class OfflineModelsSheet extends StatelessWidget {
  const OfflineModelsSheet({super.key, required this.viewModel});

  final TranslatorViewModel viewModel;

  void _openAll59LanguagesManager(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LanguagePickerSheet(
        viewModel: viewModel,
        title: 'Pengurus 59 Bahasa Offline',
        selectedLanguage: viewModel.partnerLanguage,
        onSelected: viewModel.setPartnerLanguage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final myLang = viewModel.myLanguage;
        final partnerLang = viewModel.partnerLanguage;
        final myReady = viewModel.isLanguageDownloaded(myLang.code);
        final partnerReady = viewModel.isLanguageDownloaded(partnerLang.code);
        final pairReady = viewModel.isActivePairOfflineReady;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pengurus Bahasa & Mod Offline (59 Bahasa)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Anda boleh menambah Bahasa Melayu, English, Mandarin, Jepun, Korea, Thai, Arab atau mana-mana 59 bahasa dunia pada bila-bila masa — hanya perlu muat turun sekali sahaja (~30MB setiap bahasa).',
                  style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 14),
                _StatusTile(
                  title: '${myLang.flag} Bahasa Anda: ${myLang.name}',
                  subtitle: myReady
                      ? 'Pek AI Offline sudah dimuat turun'
                      : 'Belum dimuat turun (~30MB)',
                  ready: myReady,
                ),
                const SizedBox(height: 8),
                _StatusTile(
                  title:
                      '${partnerLang.flag} Bahasa Lawan/Seller: ${partnerLang.name}',
                  subtitle: partnerReady
                      ? 'Pek AI Offline sudah dimuat turun'
                      : 'Belum dimuat turun (~30MB)',
                  ready: partnerReady,
                ),
                const SizedBox(height: 14),
                if (viewModel.isDownloadingModels) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.buyerTealLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.6),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            viewModel.downloadProgressMessage ??
                                'Sedang memuat turun pek bahasa...',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (!pairReady) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.buyerTeal,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: viewModel.downloadActivePairModels,
                      icon: const Icon(Icons.download_for_offline_rounded),
                      label: Text(
                        'Muat Turun ${myLang.name} & ${partnerLang.name}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          color: Color(0xFF15803D),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${myLang.name} ⇄ ${partnerLang.name} sudah lengkap 100% offline!',
                            style: const TextStyle(
                              color: Color(0xFF166534),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => _openAll59LanguagesManager(context),
                    icon: const Icon(Icons.language_rounded),
                    label: Text(
                      'Tambah / Muat Turun Bahasa Lain (59 Bahasa • ${viewModel.downloadedCodes.length} Sedia)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  defaultTargetPlatform == TargetPlatform.iOS
                      ? 'Pek Suara & Audio Sistem iPhone (iOS)'
                      : 'Pek Suara & Audio Sistem Android (STT & TTS)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  defaultTargetPlatform == TargetPlatform.iOS
                      ? 'Pada iPhone: Buka Settings -> Accessibility -> Spoken Content -> Voices untuk memuat turun suara Mandarin (中文) & bahasa lain bagi kegunaan offline.'
                      : 'Jika anda menambah bahasa baharu (contoh: English, Jepun, Korea), muat turun juga pek suara sistem Android bagi bahasa tersebut supaya mikrofon & suara berfungsi tanpa internet.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: viewModel.openAndroidVoiceSettings,
                        icon: const Icon(
                          Icons.mic_external_on_rounded,
                          size: 18,
                        ),
                        label: Text(
                          defaultTargetPlatform == TargetPlatform.iOS
                              ? 'Buka Settings iOS'
                              : 'Pek Mikrofon Offline',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: viewModel.openAndroidTtsSettings,
                        icon: const Icon(
                          Icons.record_voice_over_rounded,
                          size: 18,
                        ),
                        label: Text(
                          defaultTargetPlatform == TargetPlatform.iOS
                              ? 'Tetapan Suara iOS'
                              : 'Suara TTS Sistem',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Auto-mainkan audio selepas terjemah',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Terus keluarkan suara bahasa sasaran secara automatik',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  value: viewModel.autoSpeak,
                  onChanged: viewModel.setAutoSpeak,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Paksa mod mikrofon On-Device sahaja',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Biarkan tutup untuk mod hibrid automatik (disyorkan)',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  value: viewModel.preferOfflineStt,
                  onChanged: viewModel.setPreferOfflineStt,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.title,
    required this.subtitle,
    required this.ready,
  });

  final String title;
  final String subtitle;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ready ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ready ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        children: [
          Icon(
            ready ? Icons.check_circle_rounded : Icons.cloud_download_outlined,
            color: ready ? const Color(0xFF16A34A) : const Color(0xFFD97706),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
