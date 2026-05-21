import 'package:equatable/equatable.dart';

enum UserRole { student, organizer, admin }

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? profilePicture;
  final UserRole role;
  final bool isActive;
  final bool isOnboarded;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.profilePicture,
    required this.role,
    required this.isActive,
    this.isOnboarded = false,
    required this.createdAt,
    required this.updatedAt,
  });
  
  @override
  List<Object?> get props => [
    id,
    email,
    name,
    profilePicture,
    role,
    isActive,
    isOnboarded,
    createdAt,
    updatedAt,
  ];
}
