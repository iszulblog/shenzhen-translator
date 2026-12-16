import 'package:flutter/material.dart';

import '../../../../domain/models/trade_phrase.dart';
import '../../../core/app_theme.dart';
import '../view_models/translator_view_model.dart';
import 'seller_fullscreen_dialog.dart';

class PhrasebookView extends StatefulWidget {
  const PhrasebookView({super.key, required this.viewModel});

  final TranslatorViewModel viewModel;

  @override
  State<PhrasebookView> createState() => _PhrasebookViewState();
}

class _PhrasebookViewState extends State<PhrasebookView> {
  PhraseCategory? _selectedCategory;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.viewModel.allPhrases.where((p) {
      if (_selectedCategory != null && p.category != _selectedCategory) {
        return false;
      }
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return p.malay.toLowerCase().contains(q) ||
          p.english.toLowerCase().contains(q) ||
          p.chinese.contains(q) ||
          p.pinyin.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            children: [
              TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText:
                      'Cari frasa BM / English (cth: harga, wholesale, MOQ)...',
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
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('Semua'),
                        selected: _selectedCategory == null,
                        onSelected: (_) {
                          setState(() => _selectedCategory = null);
                        },
                      ),
                    ),
                    ...PhraseCategory.values.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${cat.emoji} ${cat.label}'),
                          selected: _selectedCategory == cat,
                          onSelected: (_) {
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: filtered.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final phrase = filtered[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => widget.viewModel.triggerQuickPhrase(phrase),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${phrase.category.emoji} ${phrase.category.label}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.buyerTeal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '🇲🇾 ${phrase.malay}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '🇬🇧 ${phrase.english}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                phrase.chinese,
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.buyerTeal,
                                ),
                              ),
                              Text(
                                phrase.pinyin,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: AppTheme.buyerTeal,
                              ),
                              tooltip:
                                  'Sebut dalam ${widget.viewModel.partnerLanguage.name}',
                              onPressed: () =>
                                  widget.viewModel.triggerQuickPhrase(phrase),
                              icon: const Icon(Icons.volume_up_rounded),
                            ),
                            IconButton(
                              tooltip: 'Tunjuk Skrin Penuh',
                              onPressed: () async {
                                final entry = await widget.viewModel
                                    .triggerQuickPhrase(phrase);
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => SellerFullscreenDialog(
                                      entry: entry,
                                      onSpeakNormal: () =>
                                          widget.viewModel.speakEntry(entry),
                                      onSpeakSlow: () => widget.viewModel
                                          .speakEntry(entry, slow: true),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.open_in_full_rounded,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
