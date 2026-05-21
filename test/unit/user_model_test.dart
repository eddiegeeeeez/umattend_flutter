import 'package:flutter_test/flutter_test.dart';
import 'package:umattend_flutter/data/models/user_model.dart';
import 'package:umattend_flutter/domain/entities/user_entity.dart';

void main() {
  group('UserModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 'user-1',
        'email': 'john@umindanao.edu.ph',
        'full_name': 'John Doe',
        'avatar_url': 'https://example.com/avatar.png',
        'role': 'student',
        'is_active': true,
        'is_onboarded': true,
        'created_at': '2026-01-01T00:00:00.000Z',
        'updated_at': '2026-01-01T00:00:00.000Z',
      };

      final model = UserModel.fromJson(json);

      expect(model.id, 'user-1');
      expect(model.email, 'john@umindanao.edu.ph');
      expect(model.name, 'John Doe');
      expect(model.role, UserRole.student);
      expect(model.isActive, true);
      expect(model.isOnboarded, true);
    });

    test('fromJson handles missing fields gracefully', () {
      final json = {
        'id': 'user-2',
        'created_at': '2026-01-01T00:00:00.000Z',
        'updated_at': '2026-01-01T00:00:00.000Z',
      };

      final model = UserModel.fromJson(json);

      expect(model.email, '');
      expect(model.name, 'Unknown');
      expect(model.role, UserRole.student);
      expect(model.isActive, true);
    });

    test('role parsing works for all roles', () {
      expect(
        UserModel.fromJson({
          'id': 'a',
          'role': 'admin',
          'created_at': '2026-01-01T00:00:00.000Z',
          'updated_at': '2026-01-01T00:00:00.000Z',
        }).role,
        UserRole.admin,
      );

      expect(
        UserModel.fromJson({
          'id': 'b',
          'role': 'organizer',
          'created_at': '2026-01-01T00:00:00.000Z',
          'updated_at': '2026-01-01T00:00:00.000Z',
        }).role,
        UserRole.organizer,
      );
    });

    test('fromSupabaseUser creates model from auth user data', () {
      final model = UserModel.fromSupabaseUser(
        id: 'auth-id',
        email: 'test@umindanao.edu.ph',
        name: 'Test User',
        avatarUrl: null,
      );

      expect(model.id, 'auth-id');
      expect(model.name, 'Test User');
      expect(model.role, UserRole.student);
      expect(model.profilePicture, isNull);
    });

    test('toJson roundtrips correctly', () {
      final model = UserModel.fromSupabaseUser(
        id: 'rt-id',
        email: 'rt@test.com',
        name: 'Roundtrip Test',
      );

      final json = model.toJson();
      final rebuilt = UserModel.fromJson(json);

      expect(rebuilt.id, model.id);
      expect(rebuilt.email, model.email);
      expect(rebuilt.name, model.name);
    });
  });
}
