import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs)
    : dark = _prefs.getBool('dark') ?? false,
      defaultQuery = _prefs.getString('defaultQuery') ?? '',
      photoPath = _prefs.getString('photoPath');

  final SharedPreferences _prefs;
  bool dark;
  String defaultQuery;
  String? photoPath;

  Future<void> setDark(bool value) async {
    await _prefs.setBool('dark', value);
    dark = value;
    notifyListeners();
  }

  Future<void> setDefaultQuery(String value) async {
    await _prefs.setString('defaultQuery', value);
    defaultQuery = value;
    notifyListeners();
  }

  Future<void> savePhoto(XFile source) async {
    final directory = await getApplicationDocumentsDirectory();
    final oldPath = photoPath;
    final path =
        '${directory.path}${Platform.pathSeparator}profile-photo-${DateTime.now().microsecondsSinceEpoch}.jpg';
    await source.saveTo(path);
    await _prefs.setString('photoPath', path);
    photoPath = path;
    notifyListeners();
    if (oldPath != null) {
      final old = File(oldPath);
      if (await old.exists()) await old.delete();
    }
  }
}
