import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({this._lightMode = false});

  static const _appearanceKey = 'guso.lightMode';
  bool _lightMode;
  bool get lightMode => _lightMode;

  static Future<bool> loadLightMode() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_appearanceKey) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setLightMode(bool value) async {
    _lightMode = value;
    notifyListeners();
    try {
      return await (await SharedPreferences.getInstance()).setBool(
        _appearanceKey,
        value,
      );
    } catch (_) {
      return false;
    }
  }

  bool _showConfidence = true;
  bool _showImageQuality = true;
  bool _confirmBeforeDiscard = true;

  bool get showConfidence => _showConfidence;
  bool get showImageQuality => _showImageQuality;
  bool get confirmBeforeDiscard => _confirmBeforeDiscard;

  void setShowConfidence(bool value) {
    if (_showConfidence == value) return;

    _showConfidence = value;
    notifyListeners();
  }

  void setShowImageQuality(bool value) {
    if (_showImageQuality == value) return;

    _showImageQuality = value;
    notifyListeners();
  }

  void setConfirmBeforeDiscard(bool value) {
    if (_confirmBeforeDiscard == value) return;

    _confirmBeforeDiscard = value;
    notifyListeners();
  }

  void resetToDefaults() {
    _showConfidence = true;
    _showImageQuality = true;
    _confirmBeforeDiscard = true;

    notifyListeners();
  }
}
