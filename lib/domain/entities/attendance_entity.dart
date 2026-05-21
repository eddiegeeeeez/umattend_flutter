import 'package:equatable/equatable.dart';
import '../../core/utils/typedefs.dart';

/// Attendance record entity — domain layer representation
class AttendanceEntity extends Equatable {
  final String id;
  final String eventId;
  final String userId;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? eventTitle;
  final String? eventVenue;
  final String status; // 'checked_in', 'checked_out', 'absent'

  const AttendanceEntity({
    required this.id,
    required this.eventId,
    required this.userId,
    this.checkInTime,
    this.checkOutTime,
    this.eventTitle,
    this.eventVenue,
    this.status = 'checked_in',
  });

  factory AttendanceEntity.fromJson(DataMap json) {
    // Handle nested event data from Supabase joins
    final event = json['events'] as DataMap?;

    return AttendanceEntity(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      userId: json['user_id'] as String,
      checkInTime: json['check_in_time'] != null
          ? DateTime.parse(json['check_in_time'] as String)
          : null,
      checkOutTime: json['check_out_time'] != null
          ? DateTime.parse(json['check_out_time'] as String)
          : null,
      eventTitle: event?['title'] as String? ?? json['event_title'] as String?,
      eventVenue: event?['venue'] as String? ?? json['event_venue'] as String?,
      status: json['status'] as String? ?? 'checked_in',
    );
  }

  DataMap toJson() {
    return {
      'event_id': eventId,
      'user_id': userId,
      'check_in_time': checkInTime?.toIso8601String(),
      'check_out_time': checkOutTime?.toIso8601String(),
      'status': status,
    };
  }

  bool get isCheckedIn => checkInTime != null && checkOutTime == null;
  bool get isCheckedOut => checkOutTime != null;

  @override
  List<Object?> get props => [
        id,
        eventId,
        userId,
        checkInTime,
        checkOutTime,
        status,
      ];
}
