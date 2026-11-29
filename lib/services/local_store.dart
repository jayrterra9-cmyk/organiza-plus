import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

class LocalStore {
  LocalStore._();

  static final LocalStore instance = LocalStore._();
  late SharedPreferences _preferences;

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
  }

  bool register({required String email, required String password}) {
    _preferences.setString('user_email', email.trim().toLowerCase());
    _preferences.setString('user_password', password);
    return true;
  }

  bool login({required String email, required String password}) {
    return _preferences.getString('user_email') == email.trim().toLowerCase() &&
        _preferences.getString('user_password') == password;
  }

  List<Task> tasksFor(String dateKey) {
    final raw = _preferences.getString('tasks_$dateKey');
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Task.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(String dateKey, List<Task> tasks) async {
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await _preferences.setString('tasks_$dateKey', encoded);
  }
}
