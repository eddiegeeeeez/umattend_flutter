import 'package:equatable/equatable.dart';

enum EventStatus { upcoming, ongoing, ended, cancelled }

class EventEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String venue;
  final DateTime startDate;
  final DateTime endDate;
  final int? capacity;
  final EventStatus status;
  final String? qrCode;
  final String creatorId;
  final int attendeeCount;
  final String? coverImage;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  const EventEntity({
    required this.id,
    required this.title,
    this.description,
    required this.venue,
    required this.startDate,
    required this.endDate,
    this.capacity,
    required this.status,
    this.qrCode,
    required this.creatorId,
    this.attendeeCount = 0,
    this.coverImage,
    required this.createdAt,
    required this.updatedAt,
  });
  
  @override
  List<Object?> get props => [
    id,
    title,
    description,
    venue,
    startDate,
    endDate,
    capacity,
    status,
    qrCode,
    creatorId,
    attendeeCount,
    coverImage,
    createdAt,
    updatedAt,
  ];
}
