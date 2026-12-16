import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../view_models/translator_view_model.dart';
import 'offline_models_sheet.dart';
import 'phrasebook_view.dart';
import 'rmb_calculator_view.dart';
import 'voice_translator_view.dart';

class HomeShellView extends StatefulWidget {
  const HomeShellView({super.key, required this.viewModel});

  final TranslatorViewModel viewModel;

  @override
  State<HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<HomeShellView> {
  int _currentIndex = 0;

  void _openOfflineSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => OfflineModelsSheet(viewModel: widget.viewModel),
    );
  }

  Future<void> _confirmClearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Padam Sejarah Perbualan?'),
        content: const Text(
          'Semua rekod perbualan semasa akan dipadamkan daripada skrin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Padam'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.viewModel.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final ready = vm.isActivePairOfflineReady;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vm.myLanguage.code.toUpperCase()} ⇄ ${vm.partnerLanguage.code.toUpperCase()} Translator',
                  style: const TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  '59 Bahasa Offline • Shenzhen Assistant',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ActionChip(
                  key: const Key('offline_status_chip'),
                  avatar: Icon(
                    ready
                        ? Icons.check_circle_rounded
                        : Icons.download_for_offline_rounded,
                    size: 17,
                    color: ready
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB45309),
                  ),
                  backgroundColor: ready
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEF3C7),
                  side: BorderSide.none,
                  label: Text(
                    ready ? 'Bahasa Offline' : 'Muat Turun AI',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: ready
                          ? const Color(0xFF166534)
                          : const Color(0xFF92400E),
                    ),
                  ),
                  onPressed: _openOfflineSheet,
                ),
              ),
              if (_currentIndex == 0 && vm.entries.isNotEmpty)
                IconButton(
                  tooltip: 'Padam Sejarah',
                  onPressed: _confirmClearHistory,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: [
              VoiceTranslatorView(
                viewModel: vm,
                onOpenOfflineSheet: _openOfflineSheet,
              ),
              PhrasebookView(viewModel: vm),
              RmbCalculatorView(viewModel: vm),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (idx) {
              setState(() => _currentIndex = idx);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.mic_none_rounded),
                selectedIcon: Icon(
                  Icons.mic_rounded,
                  color: AppTheme.buyerTeal,
                ),
                label: 'Suara 2-Hala',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(
                  Icons.menu_book_rounded,
                  color: AppTheme.buyerTeal,
                ),
                label: 'Frasa Shenzhen',
              ),
              NavigationDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(
                  Icons.calculate_rounded,
                  color: AppTheme.buyerTeal,
                ),
                label: 'Kira RMB ⇄ RM',
              ),
            ],
          ),
        );
      },
    );
  }
}
