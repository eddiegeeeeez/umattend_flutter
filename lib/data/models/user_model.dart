import '../../domain/entities/user_entity.dart';
import '../../core/utils/typedefs.dart';

/// JSON-serializable user model for API/database communication
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    super.profilePicture,
    required super.role,
    required super.isActive,
    super.isOnboarded,
    required super.createdAt,
    required super.updatedAt,
  });

  factory UserModel.fromJson(DataMap json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      name: json['full_name'] as String? ?? json['name'] as String? ?? 'Unknown',
      profilePicture: json['avatar_url'] as String? ?? json['profile_picture'] as String?,
      role: _parseRole(json['role'] as String?),
      isActive: json['is_active'] as bool? ?? true,
      isOnboarded: json['is_onboarded'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  DataMap toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': name,
      'avatar_url': profilePicture,
      'role': role.name,
      'is_active': isActive,
      'is_onboarded': isOnboarded,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static UserRole _parseRole(String? role) {
    return switch (role) {
      'admin' => UserRole.admin,
      'organizer' => UserRole.organizer,
      _ => UserRole.student,
    };
  }

  /// Create UserModel from Supabase auth user
  factory UserModel.fromSupabaseUser({
    required String id,
    required String email,
    String? name,
    String? avatarUrl,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name ?? email.split('@').first,
      profilePicture: avatarUrl,
      role: UserRole.student,
      isActive: true,
      isOnboarded: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? profilePicture,
    UserRole? role,
    bool? isActive,
    bool? isOnboarded,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
