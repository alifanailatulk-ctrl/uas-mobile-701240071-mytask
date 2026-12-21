
class Task {
  final int? id;
  final String? userId;
  final String title;
  final String subject;
  final String description;
  final String priority;
  final String deadline;
  final bool isCompleted;

  Task({
    this.id,
    this.userId,
    required this.title,
    required this.subject,
    required this.description,
    required this.priority,
    required this.deadline,
    this.isCompleted = false,
  });

  // Mengubah data JSON menjadi objek Task
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      subject: json['subject'],
      description: json['description'],
      priority: json['priority'],
      deadline: json['deadline'],
      isCompleted: json['isCompleted'] == 1 ||
          json['isCompleted'] == true,
    );
  }

  // Mengubah objek Task menjadi JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'subject': subject,
      'description': description,
      'priority': priority,
      'deadline': deadline,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }
}
