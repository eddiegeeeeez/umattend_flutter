import 'package:flutter_test/flutter_test.dart';
import 'package:umattend_flutter/domain/entities/attendance_entity.dart';

void main() {
  group('AttendanceEntity', () {
    test('fromJson creates entity correctly', () {
      final json = {
        'id': 'att-1',
        'event_id': 'event-1',
        'user_id': 'user-1',
        'check_in_time': '2026-06-01T09:00:00.000Z',
        'check_out_time': null,
        'status': 'checked_in',
      };

      final entity = AttendanceEntity.fromJson(json);

      expect(entity.id, 'att-1');
      expect(entity.eventId, 'event-1');
      expect(entity.userId, 'user-1');
      expect(entity.checkInTime, isNotNull);
      expect(entity.checkOutTime, isNull);
      expect(entity.status, 'checked_in');
      expect(entity.isCheckedIn, isTrue);
      expect(entity.isCheckedOut, isFalse);
    });

    test('fromJson handles nested event join data', () {
      final json = {
        'id': 'att-2',
        'event_id': 'event-2',
        'user_id': 'user-1',
        'check_in_time': '2026-06-01T09:00:00.000Z',
        'check_out_time': '2026-06-01T12:00:00.000Z',
        'status': 'checked_out',
        'events': {
          'title': 'Sample Event',
          'venue': 'Room 101',
        },
      };

      final entity = AttendanceEntity.fromJson(json);

      expect(entity.eventTitle, 'Sample Event');
      expect(entity.eventVenue, 'Room 101');
      expect(entity.isCheckedIn, isFalse);
      expect(entity.isCheckedOut, isTrue);
    });

    test('fromJson handles missing optional fields', () {
      final json = {
        'id': 'att-3',
        'event_id': 'event-3',
        'user_id': 'user-2',
      };

      final entity = AttendanceEntity.fromJson(json);

      expect(entity.checkInTime, isNull);
      expect(entity.checkOutTime, isNull);
      expect(entity.eventTitle, isNull);
      expect(entity.eventVenue, isNull);
      expect(entity.status, 'checked_in');
    });

    test('toJson produces correct output', () {
      final entity = AttendanceEntity(
        id: 'att-4',
        eventId: 'event-4',
        userId: 'user-3',
        checkInTime: DateTime(2026, 6, 1, 9),
        status: 'checked_in',
      );

      final json = entity.toJson();

      expect(json['event_id'], 'event-4');
      expect(json['user_id'], 'user-3');
      expect(json['status'], 'checked_in');
      expect(json['check_in_time'], isNotNull);
      expect(json['check_out_time'], isNull);
    });

    test('equatable compares by value', () {
      const a = AttendanceEntity(
        id: 'same', eventId: 'e1', userId: 'u1', status: 'checked_in');
      const b = AttendanceEntity(
        id: 'same', eventId: 'e1', userId: 'u1', status: 'checked_in');

      expect(a, equals(b));
    });
  });
}
