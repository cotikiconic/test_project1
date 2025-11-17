class SharedTask {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  bool isCompleted;
  bool isPriority;
  final String creatorId;
  final String friendId;
  final DateTime createdAt;

  SharedTask({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.isCompleted,
    required this.isPriority,
    required this.creatorId,
    required this.friendId,
    required this.createdAt,
  });

  factory SharedTask.fromJson(Map<String, dynamic> json) {
    return SharedTask(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: DateTime.parse(json['due_date']),
      isCompleted: json['is_completed'] ?? false,
      isPriority: json['is_priority'] ?? false,
      creatorId: json['creator_id'] ?? '',
      friendId: json['friend_id'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate.toIso8601String(),
      'is_completed': isCompleted,
      'is_priority': isPriority,
      'creator_id': creatorId,
      'friend_id': friendId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}