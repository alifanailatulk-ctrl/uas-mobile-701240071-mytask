
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import 'add_task_screen.dart';

class DetailTaskScreen extends StatelessWidget {
  final Task task;

  const DetailTaskScreen({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            _detail('Mata Kuliah', task.subject),
            _detail('Deskripsi', task.description),
            _detail('Prioritas', task.priority),
            _detail('Deadline', task.deadline),
            _detail(
              'Status',
              task.isCompleted ? 'Selesai' : 'Belum Selesai',
            ),

            const SizedBox(height: 25),

            // Tombol Edit Tugas
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final updated = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddTaskScreen(task: task),
                    ),
                  );

                  if (updated == true && context.mounted) {
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Tugas'),
              ),
            ),

            const SizedBox(height: 10),

            // Tombol Tandai Selesai
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final updatedTask = Task(
                    id: task.id,
                    title: task.title,
                    subject: task.subject,
                    description: task.description,
                    priority: task.priority,
                    deadline: task.deadline,
                    isCompleted: !task.isCompleted,
                  );

                  await context
                      .read<TaskProvider>()
                      .updateTask(updatedTask);

                  if (!context.mounted) return;

                  Navigator.pop(context);
                },
                icon: const Icon(Icons.check_circle),
                label: Text(
                  task.isCompleted
                      ? 'Tandai Belum Selesai'
                      : 'Tandai Selesai',
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Tombol Hapus Tugas
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Hapus Tugas?'),
                      content: const Text(
                        'Apakah kamu yakin ingin menghapus tugas ini?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, false),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true && context.mounted) {
                    await context
                        .read<TaskProvider>()
                        .deleteTask(task.id!);

                    if (!context.mounted) return;

                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.delete),
                label: const Text('Hapus Tugas'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.deepPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(value),
        ],
      ),
    );
  }
}
