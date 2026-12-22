import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _appearanceKey = 'guso.web.appearance';
  ThemeMode? _mode;
  ThemeMode get themeMode => _mode ?? ThemeMode.dark;
  bool _disposed = false;

  Future<void> restoreAppearance() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed || _mode != null) return;
      final stored = prefs.getString(_appearanceKey);
      _mode = ThemeMode.values.firstWhere(
        (mode) => mode.name == stored,
        orElse: () => ThemeMode.dark,
      );
      notifyListeners();
    } catch (_) {
      // Blocked browser storage should never prevent sign-in.
    }
  }

  Future<bool> setThemeMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_appearanceKey, mode.name);
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool _showConfidence = true;
  bool _showImageQuality = true;
  bool _confirmBeforeDiscard = true;

  bool get showConfidence => _showConfidence;
  bool get showImageQuality => _showImageQuality;
  bool get confirmBeforeDiscard => _confirmBeforeDiscard;

  void setShowConfidence(bool value) {
    if (_showConfidence == value) {
      return;
    }

    _showConfidence = value;
    notifyListeners();
  }

  void setShowImageQuality(bool value) {
    if (_showImageQuality == value) {
      return;
    }

    _showImageQuality = value;
    notifyListeners();
  }

  void setConfirmBeforeDiscard(bool value) {
    if (_confirmBeforeDiscard == value) {
      return;
    }

    _confirmBeforeDiscard = value;
    notifyListeners();
  }

  void resetToDefaults() {
    _showConfidence = true;
    _showImageQuality = true;
    _confirmBeforeDiscard = true;
    setThemeMode(ThemeMode.dark);
  }
}
