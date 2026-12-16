import 'package:flutter/material.dart';

import '../../../../data/data_sources/shenzhen_phrase_catalog.dart';
import '../../../core/app_theme.dart';
import '../view_models/translator_view_model.dart';
import 'seller_fullscreen_dialog.dart';

class RmbCalculatorView extends StatefulWidget {
  const RmbCalculatorView({super.key, required this.viewModel});

  final TranslatorViewModel viewModel;

  @override
  State<RmbCalculatorView> createState() => _RmbCalculatorViewState();
}

class _RmbCalculatorViewState extends State<RmbCalculatorView> {
  final TextEditingController _rmbController = TextEditingController(
    text: '100',
  );
  final TextEditingController _qtyController = TextEditingController(text: '1');
  final TextEditingController _targetBargainController = TextEditingController(
    text: '80',
  );

  @override
  void dispose() {
    _rmbController.dispose();
    _qtyController.dispose();
    _targetBargainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rate = widget.viewModel.rmbToMyrRate;
    final unitRmb = double.tryParse(_rmbController.text.trim()) ?? 0.0;
    final qty = int.tryParse(_qtyController.text.trim()) ?? 1;
    final safeQty = qty < 1 ? 1 : qty;
    final unitMyr = unitRmb * rate;
    final totalRmb = unitRmb * safeQty;
    final totalMyr = totalRmb * rate;

    final targetRmb =
        double.tryParse(_targetBargainController.text.trim()) ?? 0.0;
    final previewOffer = ShenzhenPhraseCatalog.buildBargainOffer(
      targetRmb,
      quantity: safeQty > 1 ? safeQty : null,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Exchange Rate Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.currency_yuan_rounded,
                      color: AppTheme.buyerTeal,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Kadar Tukaran Offline: ¥1 RMB = RM ${rate.toStringAsFixed(3)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [0.60, 0.62, 0.64, 0.66].map((preset) {
                    final selected = (rate - preset).abs() < 0.001;
                    return ChoiceChip(
                      label: Text('RM ${preset.toStringAsFixed(2)}'),
                      selected: selected,
                      onSelected: (_) =>
                          widget.viewModel.updateExchangeRate(preset),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Seller Price -> MYR Converter
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kira Harga Seller (RMB ¥ → Ringgit RM)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _rmbController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Harga 1 Unit (RMB ¥)',
                          prefixText: '¥ ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Kuantiti',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.buyerTealLight.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1 Unit: RM ${unitMyr.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.buyerTeal,
                        ),
                      ),
                      if (safeQty > 1) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Jumlah ($safeQty unit): ¥${totalRmb.toStringAsFixed(1)} ≈ RM ${totalMyr.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Counter-Offer Voice Generator for Seller
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sebut Harga Tawar Kepada Seller (Audio Cina)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Masukkan harga RMB yang anda mahu tawar, kemudian tekan butang untuk sebut dalam Bahasa Cina.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _targetBargainController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Harga Tawar Anda per Unit (RMB ¥)',
                    prefixText: '¥ ',
                    suffixText:
                        '≈ RM ${(targetRmb * rate).toStringAsFixed(2)}',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        previewOffer.chinese,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        previewOffer.pinyin,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        previewOffer.malay,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.buyerTeal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.sellerCrimson,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: targetRmb <= 0
                        ? null
                        : () async {
                            final entry = await widget.viewModel
                                .triggerBargainOffer(
                                  targetRmb,
                                  quantity: safeQty > 1 ? safeQty : null,
                                );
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
                    icon: const Icon(Icons.campaign_rounded),
                    label: const Text(
                      'Sebut & Tunjuk Tawar Harga ke Seller',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
