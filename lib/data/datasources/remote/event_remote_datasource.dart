import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/entities/event_entity.dart';
import '../../../domain/entities/attendance_entity.dart';
import '../../models/event_model.dart';

/// Remote data source for event and attendance operations via Supabase
class EventRemoteDataSource {
  final SupabaseClient _client;
  static const _uuid = Uuid();

  EventRemoteDataSource(this._client);

  /// Fetch all events with optional filters
  Future<List<EventModel>> getEvents({
    EventStatus? status,
    int page = 0,
    int limit = AppConstants.defaultPageSize,
  }) async {
    try {
      var query = _client
          .from(AppConstants.eventsTable)
          .select();

      if (status != null) {
        final data = await query
            .eq('status', status.name)
            .order('start_date', ascending: true)
            .range(page * limit, (page + 1) * limit - 1);
        return (data as List).map((e) => EventModel.fromJson(e)).toList();
      }

      final data = await query
          .order('start_date', ascending: true)
          .range(page * limit, (page + 1) * limit - 1);
      return (data as List).map((e) => EventModel.fromJson(e)).toList();
    } catch (e) {
      log.e('Failed to fetch events: $e');
      throw ServerException(message: 'Failed to load events: ${e.toString()}');
    }
  }

  /// Fetch a single event by ID
  Future<EventModel> getEventById(String id) async {
    try {
      final data = await _client
          .from(AppConstants.eventsTable)
          .select()
          .eq('id', id)
          .single();

      return EventModel.fromJson(data);
    } catch (e) {
      log.e('Failed to fetch event $id: $e');
      throw ServerException(message: 'Event not found');
    }
  }

  /// Create a new event
  Future<EventModel> createEvent({
    required String title,
    String? description,
    required String venue,
    required DateTime startDate,
    required DateTime endDate,
    int? capacity,
    required String creatorId,
  }) async {
    try {
      final eventId = _uuid.v4();
      final qrCode = 'umattend:event:$eventId';

      final eventData = {
        'id': eventId,
        'title': title,
        'description': description,
        'venue': venue,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'capacity': capacity,
        'status': 'upcoming',
        'qr_code': qrCode,
        'creator_id': creatorId,
        'attendee_count': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final data = await _client
          .from(AppConstants.eventsTable)
          .insert(eventData)
          .select()
          .single();

      return EventModel.fromJson(data);
    } catch (e) {
      log.e('Failed to create event: $e');
      throw ServerException(message: 'Failed to create event: ${e.toString()}');
    }
  }

  /// Update an event
  Future<EventModel> updateEvent(String id, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();

      final data = await _client
          .from(AppConstants.eventsTable)
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return EventModel.fromJson(data);
    } catch (e) {
      log.e('Failed to update event $id: $e');
      throw ServerException(message: 'Failed to update event');
    }
  }

  /// Delete an event
  Future<void> deleteEvent(String id) async {
    try {
      await _client.from(AppConstants.eventsTable).delete().eq('id', id);
    } catch (e) {
      log.e('Failed to delete event $id: $e');
      throw ServerException(message: 'Failed to delete event');
    }
  }

  /// Check in to an event
  Future<AttendanceEntity> checkIn(String eventId, String userId) async {
    try {
      // Check if already checked in
      final existing = await _client
          .from(AppConstants.attendanceTable)
          .select()
          .eq('event_id', eventId)
          .eq('user_id', userId)
          .eq('status', 'checked_in')
          .maybeSingle();

      if (existing != null) {
        throw const ServerException(message: 'Already checked in to this event');
      }

      final recordId = _uuid.v4();
      final record = {
        'id': recordId,
        'event_id': eventId,
        'user_id': userId,
        'check_in_time': DateTime.now().toIso8601String(),
        'status': 'checked_in',
      };

      final data = await _client
          .from(AppConstants.attendanceTable)
          .insert(record)
          .select()
          .single();

      // Increment attendee count
      await _client.rpc('increment_attendee_count', params: {'event_id_param': eventId});

      return AttendanceEntity.fromJson(data);
    } catch (e) {
      if (e is ServerException) rethrow;
      log.e('Check-in failed: $e');
      throw ServerException(message: 'Check-in failed: ${e.toString()}');
    }
  }

  /// Check out from an event
  Future<AttendanceEntity> checkOut(String eventId, String userId) async {
    try {
      final data = await _client
          .from(AppConstants.attendanceTable)
          .update({
            'check_out_time': DateTime.now().toIso8601String(),
            'status': 'checked_out',
          })
          .eq('event_id', eventId)
          .eq('user_id', userId)
          .eq('status', 'checked_in')
          .select()
          .single();

      return AttendanceEntity.fromJson(data);
    } catch (e) {
      log.e('Check-out failed: $e');
      throw ServerException(message: 'Check-out failed: ${e.toString()}');
    }
  }

  /// Get user's attendance history
  Future<List<AttendanceEntity>> getAttendanceHistory(String userId) async {
    try {
      final data = await _client
          .from(AppConstants.attendanceTable)
          .select('*, events(title, venue)')
          .eq('user_id', userId)
          .order('check_in_time', ascending: false);

      return (data as List).map((e) => AttendanceEntity.fromJson(e)).toList();
    } catch (e) {
      log.e('Failed to fetch attendance history: $e');
      throw ServerException(message: 'Failed to load attendance history');
    }
  }

  /// Get events created by the current user
  Future<List<EventModel>> getMyEvents(String userId) async {
    try {
      final data = await _client
          .from(AppConstants.eventsTable)
          .select()
          .eq('creator_id', userId)
          .order('created_at', ascending: false);

      return (data as List).map((e) => EventModel.fromJson(e)).toList();
    } catch (e) {
      log.e('Failed to fetch user events: $e');
      throw ServerException(message: 'Failed to load your events');
    }
  }

  /// Get attendance stats for a user
  Future<Map<String, int>> getAttendanceStats(String userId) async {
    try {
      final records = await _client
          .from(AppConstants.attendanceTable)
          .select('status')
          .eq('user_id', userId);

      final total = (records as List).length;
      final checkedIn = records.where((r) => r['status'] == 'checked_in').length;
      final checkedOut = records.where((r) => r['status'] == 'checked_out').length;

      return {
        'total': total,
        'checked_in': checkedIn,
        'checked_out': checkedOut,
      };
    } catch (e) {
      log.e('Failed to fetch attendance stats: $e');
      return {'total': 0, 'checked_in': 0, 'checked_out': 0};
    }
  }
}
