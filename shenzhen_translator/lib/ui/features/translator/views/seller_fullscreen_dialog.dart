import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/conversation_entry.dart';
import '../../../core/app_theme.dart';

class SellerFullscreenDialog extends StatefulWidget {
  const SellerFullscreenDialog({
    super.key,
    required this.entry,
    required this.onSpeakNormal,
    required this.onSpeakSlow,
  });

  final ConversationEntry entry;
  final VoidCallback onSpeakNormal;
  final VoidCallback onSpeakSlow;

  @override
  State<SellerFullscreenDialog> createState() => _SellerFullscreenDialogState();
}

class _SellerFullscreenDialogState extends State<SellerFullscreenDialog> {
  bool _flippedForCounter = false;

  @override
  Widget build(BuildContext context) {
    final isMySlot = widget.entry.speakerSlot == SpeakerSlot.myLanguage;
    final accent = isMySlot ? AppTheme.buyerTeal : AppTheme.sellerCrimson;
    final srcLang = widget.entry.sourceLanguage;
    final dstLang = widget.entry.targetLanguage;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: Text(
          '${dstLang.flag} ${dstLang.name}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              setState(() => _flippedForCounter = !_flippedForCounter);
            },
            icon: const Icon(Icons.screen_rotation_alt, color: Colors.amber),
            label: Text(
              _flippedForCounter ? 'Tegak' : 'Putar 180°',
              style: const TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Transform.rotate(
                  angle: _flippedForCounter ? math.pi : 0,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: accent, width: 3),
                    ),
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${dstLang.flag} ${dstLang.name}',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            SelectableText(
                              widget.entry.translatedText,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 38,
                                height: 1.25,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            if (widget.entry.pinyin != null &&
                                widget.entry.pinyin!.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Text(
                                widget.entry.pinyin!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFF475569),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            const Divider(),
                            const SizedBox(height: 12),
                            Text(
                              '${srcLang.flag} ${widget.entry.sourceText}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: widget.onSpeakNormal,
                      icon: const Icon(Icons.volume_up_rounded, size: 26),
                      label: Text(
                        dstLang.code == 'zh'
                            ? 'Main Audio (播放语音)'
                            : 'Main Audio (${dstLang.code.toUpperCase()})',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: widget.onSpeakSlow,
                      icon: const Icon(Icons.slow_motion_video_rounded),
                      label: const Text('Perlahan'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: 'Salin Teks',
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: widget.entry.translatedText),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Teks disalin ke papan keratan'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
