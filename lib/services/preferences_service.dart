import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';

class PreferencesService {
  static const String _usersKey = 'registered_users';
  static const String _loggedUserKey = 'logged_user';
  static const String _tasksPrefix = 'tasks_';
  static const String _isLoggedInKey = 'is_logged_in';

  // ─── USUARIOS ────────────────────────────────────────────────

  Future<bool> registerUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getAllUsers();

    // Verificar si ya existe el email
    final exists = users.any((u) => u.email == user.email);
    if (exists) return false;

    users.add(user);
    final encoded = jsonEncode(users.map((u) => u.toMap()).toList());
    await prefs.setString(_usersKey, encoded);
    return true;
  }

  Future<List<UserModel>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    final List decoded = jsonDecode(raw);
    return decoded.map((e) => UserModel.fromMap(e)).toList();
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final users = await getAllUsers();
    try {
      final user = users.firstWhere(
            (u) => u.email == email && u.password == password,
      );
      await saveLoggedUser(user);
      return user;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLoggedUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_loggedUserKey, jsonEncode(user.toMap()));
    await prefs.setBool(_isLoggedInKey, true);
  }

  Future<UserModel?> getLoggedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_loggedUserKey);
    if (raw == null) return null;
    return UserModel.fromMap(jsonDecode(raw));
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedUserKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  // ─── TAREAS ──────────────────────────────────────────────────

  String _tasksKey(String userId) => '$_tasksPrefix$userId';

  Future<List<TaskModel>> getTasks(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey(userId));
    if (raw == null) return [];
    final List decoded = jsonDecode(raw);
    return decoded.map((e) => TaskModel.fromMap(e)).toList();
  }

  Future<void> saveTasks(String userId, List<TaskModel> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((t) => t.toMap()).toList());
    await prefs.setString(_tasksKey(userId), encoded);
  }

  Future<void> addTask(String userId, TaskModel task) async {
    final tasks = await getTasks(userId);
    tasks.add(task);
    await saveTasks(userId, tasks);
  }

  Future<void> updateTask(String userId, TaskModel updated) async {
    final tasks = await getTasks(userId);
    final index = tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      tasks[index] = updated;
      await saveTasks(userId, tasks);
    }
  }

  Future<void> deleteTask(String userId, String taskId) async {
    final tasks = await getTasks(userId);
    tasks.removeWhere((t) => t.id == taskId);
    await saveTasks(userId, tasks);
  }

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}