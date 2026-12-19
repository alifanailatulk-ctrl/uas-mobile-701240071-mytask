
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/database_helper.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Mengambil semua data tugas
  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await DatabaseHelper.instance.getTasks();
    } catch (e) {
      _errorMessage = 'Gagal mengambil data tugas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan tugas
  Future<void> addTask(Task task) async {
    try {
      await DatabaseHelper.instance.insertTask(task);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Gagal menambahkan tugas: $e';
      notifyListeners();
    }
  }

  // Mengubah tugas
  Future<void> updateTask(Task task) async {
    try {
      await DatabaseHelper.instance.updateTask(task);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Gagal mengubah tugas: $e';
      notifyListeners();
    }
  }

  // Menghapus tugas
  Future<void> deleteTask(int id) async {
    try {
      await DatabaseHelper.instance.deleteTask(id);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Gagal menghapus tugas: $e';
      notifyListeners();
    }
  }

  // Menghitung tugas yang selesai
  int get completedTasks =>
      _tasks.where((task) => task.isCompleted).length;

  // Menghitung tugas yang belum selesai
  int get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).length;
}
