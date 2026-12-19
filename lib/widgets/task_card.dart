
import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: ListTile(
        leading: const Icon(
          Icons.assignment,
          color: Colors.deepPurple,
        ),
        title: Text(
          task.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${task.subject}\nDeadline: ${task.deadline}',
        ),
        trailing: Icon(
          task.isCompleted
              ? Icons.check_circle
              : Icons.arrow_forward_ios,
          color: Colors.deepPurple,
        ),
        onTap: onTap,
      ),
    );
  }
}
