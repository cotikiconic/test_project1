class Friend {
  final String id;
  final String friendshipCode;
  final String requesterId;
  final String receiverId;
  final String status;
  final DateTime createdAt;

  Friend({
    required this.id,
    required this.friendshipCode,
    required this.requesterId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
  });

  factory Friend.fromJson(Map<String, dynamic> json) {
    return Friend(
      id: json['id'] ?? '',
      friendshipCode: json['friendship_code'] ?? '',
      requesterId: json['requester_id'] ?? '',
      receiverId: json['receiver_id'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'friendship_code': friendshipCode,
      'requester_id': requesterId,
      'receiver_id': receiverId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}