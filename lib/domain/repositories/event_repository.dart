import '../../core/utils/typedefs.dart';
import '../entities/event_entity.dart';
import '../entities/attendance_entity.dart';

/// Abstract event repository contract
abstract class EventRepository {
  /// Fetch all events with optional filters
  ResultFuture<List<EventEntity>> getEvents({
    EventStatus? status,
    int page,
    int limit,
  });

  /// Fetch single event by ID
  ResultFuture<EventEntity> getEventById(String id);

  /// Create new event
  ResultFuture<EventEntity> createEvent({
    required String title,
    String? description,
    required String venue,
    required DateTime startDate,
    required DateTime endDate,
    int? capacity,
  });

  /// Update event
  ResultFuture<EventEntity> updateEvent(String id, Map<String, dynamic> data);

  /// Delete event
  ResultFuture<void> deleteEvent(String id);

  /// Check in to event
  ResultFuture<AttendanceEntity> checkIn(String eventId);

  /// Check out from event
  ResultFuture<AttendanceEntity> checkOut(String eventId);

  /// Get user's attendance history
  ResultFuture<List<AttendanceEntity>> getAttendanceHistory();

  /// Get events created by current user
  ResultFuture<List<EventEntity>> getMyEvents();

  /// Get attendance statistics
  ResultFuture<Map<String, int>> getAttendanceStats();
}
