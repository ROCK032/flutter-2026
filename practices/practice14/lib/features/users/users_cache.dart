// В нём будем сохранять последний список пользователей в файл users.json.
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/env.dart';
import 'user.dart';

class UsersCache {
  Future<File> _file(String host) async {
    final directory = await getApplicationDocumentsDirectory();
    final name = host == Env.defaultHost
        ? 'users.json'
        : 'users-${Uri.encodeComponent(host)}.json';
    return File(
      '${directory.path}${Platform.pathSeparator}$name',
    ); // собирает полный путь к файлу users.json
  }

  Future<void> save(List<User> users, {String host = Env.defaultHost}) async {
    // превращает объекты User в JSON и записывает его
    final file = await _file(host);
    final json = jsonEncode([for (final user in users) user.toJson()]);

    final tempFile = File('${file.path}.tmp');
    await tempFile.writeAsString(json, flush: true);
    await tempFile.rename(file.path);
  }

  Future<List<User>?> load({String host = Env.defaultHost}) async {
    // load() читает JSON и восстанавливает объекты User
    final file = await _file(host);
    if (!await file.exists()) {
      return null; // 	Проверяет, есть ли файл по этому адресу
    }
    final data = jsonDecode(await file.readAsString()) as List<dynamic>;
    return [
      for (final item in data) User.fromJson(item as Map<String, dynamic>),
    ];
  }
}
