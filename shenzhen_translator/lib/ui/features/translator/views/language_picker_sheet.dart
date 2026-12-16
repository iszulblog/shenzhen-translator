import 'package:flutter/material.dart';

import '../../../../domain/models/app_language.dart';
import '../../../core/app_theme.dart';
import '../view_models/translator_view_model.dart';

class LanguagePickerSheet extends StatefulWidget {
  const LanguagePickerSheet({
    super.key,
    required this.viewModel,
    required this.title,
    required this.selectedLanguage,
    required this.onSelected,
  });

  final TranslatorViewModel viewModel;
  final String title;
  final AppLanguage selectedLanguage;
  final ValueChanged<AppLanguage> onSelected;

  @override
  State<LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<LanguagePickerSheet> {
  String _query = '';
  bool _onlyDownloaded = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.refreshAll59LanguageStatuses();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final languages = vm.supportedLanguages.where((lang) {
          if (_onlyDownloaded && !vm.isLanguageDownloaded(lang.code)) {
            return false;
          }
          if (_query.trim().isEmpty) return true;
          final q = _query.toLowerCase();
          return lang.name.toLowerCase().contains(q) ||
              lang.code.toLowerCase().contains(q);
        }).toList();

        return DraggableScrollableSheet(
          initialChildSize: 0.82,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Pilih mana-mana daripada 59 bahasa. Tekan ikon muat turun (⬇) untuk simpan bahasa baharu ke dalam telefon supaya berfungsi offline.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText:
                              'Cari bahasa (cth: English, Jepun, Korea, Arab)...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          isDense: true,
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          FilterChip(
                            label: const Text('Semua 59 Bahasa'),
                            selected: !_onlyDownloaded,
                            onSelected: (_) =>
                                setState(() => _onlyDownloaded = false),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: Text(
                              'Sudah Dimuat Turun (${vm.downloadedCodes.length})',
                            ),
                            selected: _onlyDownloaded,
                            onSelected: (_) =>
                                setState(() => _onlyDownloaded = true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    itemCount: languages.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final lang = languages[index];
                      final isSelected =
                          lang.code == widget.selectedLanguage.code;
                      final isDownloaded = vm.isLanguageDownloaded(lang.code);
                      final isDownloadingThis =
                          vm.downloadingLangCode == lang.code;

                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: isSelected
                            ? AppTheme.buyerTealLight.withValues(alpha: 0.45)
                            : null,
                        leading: Text(
                          lang.flag,
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(
                          lang.name,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          isDownloaded
                              ? '✓ Sedia Offline (${lang.code.toUpperCase()})'
                              : 'Belum dimuat turun • ~30MB (${lang.code.toUpperCase()})',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDownloaded
                                ? const Color(0xFF15803D)
                                : const Color(0xFF64748B),
                            fontWeight: isDownloaded
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        trailing: isDownloadingThis
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : isDownloaded
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.offline_pin_rounded,
                                    color: Color(0xFF16A34A),
                                  ),
                                  if (lang.code != 'en')
                                    IconButton(
                                      tooltip: 'Padam pek bahasa ini',
                                      onPressed: vm.isDownloadingModels
                                          ? null
                                          : () => vm.deleteSingleLanguage(
                                              lang.code,
                                            ),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 20,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                ],
                              )
                            : OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: vm.isDownloadingModels
                                    ? null
                                    : () =>
                                          vm.downloadSingleLanguage(lang.code),
                                icon: const Icon(
                                  Icons.download_rounded,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Download',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                        onTap: () {
                          widget.onSelected(lang);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
