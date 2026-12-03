//  класс, который хранит две настройки приложения: тёмную тему и фильтр по городу.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    required this._city,
    String? hostOverride,
  }) : _hostOverride = hostOverride;

  static const apiHostPreference = 'developerApiHost';

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _hostOverride;

  bool get dark => _dark;
  String? get city => _city;
  String? get hostOverride => kDebugMode ? _hostOverride : null;

  Future<void> setHostOverride(String? value) async {
    if (!kDebugMode || value == _hostOverride) return;

    if (value == null) {
      await _prefs.remove(apiHostPreference);
    } else {
      await _prefs.setString(apiHostPreference, value);
    }
    _hostOverride = value;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();

    if (value == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }
}
