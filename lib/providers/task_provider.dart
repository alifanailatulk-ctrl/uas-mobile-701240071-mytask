
import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Mengatur pengingat tanpa mengganggu penyimpanan tugas.
  Future<void> _syncReminder(Task task, int id) async {
    try {
      await NotificationService.cancelReminder(id);

      if (task.isCompleted) return;

      final deadline = DateTime.tryParse(task.deadline);
      if (deadline == null) return;

      final reminderTime = DateTime(
        deadline.year,
        deadline.month,
        deadline.day,
      ).subtract(const Duration(days: 1)).add(
            const Duration(hours: 9),
          );

      if (reminderTime.isAfter(DateTime.now())) {
        await NotificationService.scheduleReminder(
          id: id,
          title: task.title,
          reminderTime: reminderTime,
        );
      }
    } catch (e) {
      debugPrint('Pengingat gagal diatur: $e');
    }
  }

  // Mengambil data tugas.
  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await DatabaseHelper.instance.getTasks();

      // Pengingat tidak boleh menghalangi tampilan tugas.
      for (final task in _tasks) {
        if (task.id != null) {
          await _syncReminder(task, task.id!);
        }
      }
    } catch (e) {
      _errorMessage = 'Gagal mengambil data tugas: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan tugas.
  Future<void> addTask(Task task) async {
    try {
      await DatabaseHelper.instance.insertTask(task);

      // Ambil data terlebih dahulu.
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Gagal menambahkan tugas: $e';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  // Mengubah tugas.
  Future<void> updateTask(Task task) async {
    try {
      await DatabaseHelper.instance.updateTask(task);

      if (task.id != null) {
        await _syncReminder(task, task.id!);
      }

      await loadTasks();
    } catch (e) {
      _errorMessage = 'Gagal mengubah tugas: $e';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  // Menghapus tugas.
  Future<void> deleteTask(int id) async {
    try {
      await NotificationService.cancelReminder(id);
      await DatabaseHelper.instance.deleteTask(id);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Gagal menghapus tugas: $e';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  int get completedTasks =>
      _tasks.where((task) => task.isCompleted).length;

  int get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).length;
}
