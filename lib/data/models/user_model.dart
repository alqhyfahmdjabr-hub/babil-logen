/// نموذج المستخدم
class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? ownerId;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.ownerId,
    required this.createdAt,
  });

  bool get isOwner => role == UserRole.owner;
  bool get isWorker => role == UserRole.worker;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: UserRole.values.firstWhere(
        (r) => r.name == json['role'],
        orElse: () => UserRole.worker,
      ),
      ownerId: json['owner_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

enum UserRole { owner, worker }
