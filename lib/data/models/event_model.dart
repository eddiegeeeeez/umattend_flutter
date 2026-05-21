import '../../domain/entities/event_entity.dart';
import '../../core/utils/typedefs.dart';

/// JSON-serializable event model for API/database communication
class EventModel extends EventEntity {
  const EventModel({
    required super.id,
    required super.title,
    super.description,
    required super.venue,
    required super.startDate,
    required super.endDate,
    super.capacity,
    required super.status,
    super.qrCode,
    required super.creatorId,
    super.attendeeCount,
    super.coverImage,
    required super.createdAt,
    required super.updatedAt,
  });

  factory EventModel.fromJson(DataMap json) {
    return EventModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled Event',
      description: json['description'] as String?,
      venue: json['venue'] as String? ?? 'TBD',
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      capacity: json['capacity'] as int?,
      status: _parseStatus(json['status'] as String?),
      qrCode: json['qr_code'] as String?,
      creatorId: json['creator_id'] as String? ?? '',
      attendeeCount: json['attendee_count'] as int? ?? 0,
      coverImage: json['cover_image'] as String?,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  DataMap toJson() {
    return {
      'title': title,
      'description': description,
      'venue': venue,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'capacity': capacity,
      'status': status.name,
      'qr_code': qrCode,
      'creator_id': creatorId,
      'cover_image': coverImage,
    };
  }

  static EventStatus _parseStatus(String? status) {
    return switch (status) {
      'ongoing' => EventStatus.ongoing,
      'ended' => EventStatus.ended,
      'cancelled' => EventStatus.cancelled,
      _ => EventStatus.upcoming,
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? venue,
    DateTime? startDate,
    DateTime? endDate,
    int? capacity,
    EventStatus? status,
    String? qrCode,
    String? creatorId,
    int? attendeeCount,
    String? coverImage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      venue: venue ?? this.venue,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      capacity: capacity ?? this.capacity,
      status: status ?? this.status,
      qrCode: qrCode ?? this.qrCode,
      creatorId: creatorId ?? this.creatorId,
      attendeeCount: attendeeCount ?? this.attendeeCount,
      coverImage: coverImage ?? this.coverImage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
