import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

enum TaskFilter { all, active, completed }

class TaskProvider extends ChangeNotifier {
  static const _storeKey = 'tasks_v1';

  final List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  bool _loaded = false;

  bool get isLoaded => _loaded;
  TaskFilter get filter => _filter;

  List<Task> get tasks {
    switch (_filter) {
      case TaskFilter.active:
        return _tasks.where((t) => !t.isDone).toList();
      case TaskFilter.completed:
        return _tasks.where((t) => t.isDone).toList();
      case TaskFilter.all:
      default:
        return List.unmodifiable(_tasks);
    }
  }

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storeKey);
    if (raw != null && raw.isNotEmpty) {
      final List list = jsonDecode(raw) as List;
      _tasks
        ..clear()
        ..addAll(list.map((e) => Task.fromJson(e as Map<String, dynamic>)));
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _tasks.map((t) => t.toJson()).toList();
    await prefs.setString(_storeKey, jsonEncode(jsonList));
  }

  void setFilter(TaskFilter value) {
    _filter = value;
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    final t = Task.newTask(title);
    _tasks.insert(0, t);
    await _save();
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i].isDone = !_tasks[i].isDone;
    await _save();
    notifyListeners();
  }

  Future<void> editTask(String id, String newTitle) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i].title = newTitle.trim();
    await _save();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    _tasks.removeWhere((t) => t.isDone);
    await _save();
    notifyListeners();
  }
}
