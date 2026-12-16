import 'package:flutter/material.dart';

import 'data/repositories/translator_repository.dart';
import 'data/services/mlkit_translation_service.dart';
import 'data/services/speech_input_service.dart';
import 'data/services/tts_output_service.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/translator/view_models/translator_view_model.dart';
import 'ui/features/translator/views/home_shell_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final mlKitService = MlKitTranslationService();
  final repository = TranslatorRepository(mlKitService: mlKitService);
  final speechService = SpeechInputService();
  final ttsService = TtsOutputService();

  final viewModel = TranslatorViewModel(
    repository: repository,
    speechService: speechService,
    ttsService: ttsService,
  )..initialize();

  runApp(ShenzhenTranslatorApp(viewModel: viewModel));
}

class ShenzhenTranslatorApp extends StatelessWidget {
  const ShenzhenTranslatorApp({super.key, required this.viewModel});

  final TranslatorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MY-CN Offline Translator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: HomeShellView(viewModel: viewModel),
    );
  }
}
