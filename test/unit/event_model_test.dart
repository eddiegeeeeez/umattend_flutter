import 'package:flutter_test/flutter_test.dart';
import 'package:umattend_flutter/data/models/event_model.dart';
import 'package:umattend_flutter/domain/entities/event_entity.dart';

void main() {
  group('EventModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 'test-id',
        'title': 'Test Event',
        'description': 'A test event',
        'venue': 'Room 101',
        'start_date': '2026-06-01T09:00:00.000Z',
        'end_date': '2026-06-01T12:00:00.000Z',
        'capacity': 100,
        'status': 'upcoming',
        'qr_code': 'umattend:event:test-id',
        'creator_id': 'user-1',
        'attendee_count': 5,
        'created_at': '2026-05-20T00:00:00.000Z',
        'updated_at': '2026-05-20T00:00:00.000Z',
      };

      final model = EventModel.fromJson(json);

      expect(model.id, 'test-id');
      expect(model.title, 'Test Event');
      expect(model.venue, 'Room 101');
      expect(model.status, EventStatus.upcoming);
      expect(model.capacity, 100);
      expect(model.attendeeCount, 5);
    });

    test('toJson produces correct output', () {
      final model = EventModel(
        id: 'test-id',
        title: 'Test Event',
        venue: 'Room 101',
        startDate: DateTime(2026, 6, 1, 9),
        endDate: DateTime(2026, 6, 1, 12),
        status: EventStatus.upcoming,
        creatorId: 'user-1',
        createdAt: DateTime(2026, 5, 20),
        updatedAt: DateTime(2026, 5, 20),
      );

      final json = model.toJson();

      expect(json['title'], 'Test Event');
      expect(json['venue'], 'Room 101');
      expect(json['status'], 'upcoming');
      expect(json['creator_id'], 'user-1');
    });

    test('status parsing handles unknown values', () {
      final json = {
        'id': 'x',
        'title': 'Test',
        'venue': 'V',
        'start_date': '2026-06-01T00:00:00.000Z',
        'end_date': '2026-06-01T01:00:00.000Z',
        'status': 'invalid_status',
        'creator_id': 'u1',
      };

      final model = EventModel.fromJson(json);
      expect(model.status, EventStatus.upcoming); // defaults to upcoming
    });
  });
}
