class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final bool hideMyTasks; // Добавляем новое поле
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.hideMyTasks = false, // По умолчанию false
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      hideMyTasks: json['hide_my_tasks'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'hide_my_tasks': hideMyTasks,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}