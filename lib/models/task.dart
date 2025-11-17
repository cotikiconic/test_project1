class Task {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool isPriority;
  bool isCompleted;
  final String userId;
  final DateTime? createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.isPriority,
    required this.userId,
    this.isCompleted = false,
    this.createdAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: DateTime.parse(json['due_date']),
      isPriority: json['is_priority'] ?? false,
      isCompleted: json['is_completed'] ?? false,
      userId: json['user_id'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate.toIso8601String(),
      'is_priority': isPriority,
      'is_completed': isCompleted,
      'user_id': userId,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}