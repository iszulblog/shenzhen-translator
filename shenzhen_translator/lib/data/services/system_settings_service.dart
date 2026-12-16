import 'package:flutter/services.dart';

class SystemSettingsService {
  static const MethodChannel _channel = MethodChannel(
    'com.quasar.shenzhen_translator/system_settings',
  );

  Future<bool> openTtsSettings() async {
    try {
      final res = await _channel.invokeMethod<bool>('openTtsSettings');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openVoiceInputSettings() async {
    try {
      final res = await _channel.invokeMethod<bool>('openVoiceInputSettings');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
