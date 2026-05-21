import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/utils/typedefs.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/remote/event_remote_datasource.dart';

/// Implementation of EventRepository using Supabase
class EventRepositoryImpl implements EventRepository {
  final EventRemoteDataSource _remoteDataSource;
  final SupabaseClient _client;

  EventRepositoryImpl(this._remoteDataSource, this._client);

  String get _userId => _client.auth.currentUser?.id ?? '';

  @override
  ResultFuture<List<EventEntity>> getEvents({
    EventStatus? status,
    int page = 0,
    int limit = 20,
  }) async {
    try {
      final events = await _remoteDataSource.getEvents(
        status: status,
        page: page,
        limit: limit,
      );
      return Right(events);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<EventEntity> getEventById(String id) async {
    try {
      final event = await _remoteDataSource.getEventById(id);
      return Right(event);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<EventEntity> createEvent({
    required String title,
    String? description,
    required String venue,
    required DateTime startDate,
    required DateTime endDate,
    int? capacity,
  }) async {
    try {
      final event = await _remoteDataSource.createEvent(
        title: title,
        description: description,
        venue: venue,
        startDate: startDate,
        endDate: endDate,
        capacity: capacity,
        creatorId: _userId,
      );
      return Right(event);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<EventEntity> updateEvent(String id, Map<String, dynamic> data) async {
    try {
      final event = await _remoteDataSource.updateEvent(id, data);
      return Right(event);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<void> deleteEvent(String id) async {
    try {
      await _remoteDataSource.deleteEvent(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<AttendanceEntity> checkIn(String eventId) async {
    try {
      final record = await _remoteDataSource.checkIn(eventId, _userId);
      return Right(record);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<AttendanceEntity> checkOut(String eventId) async {
    try {
      final record = await _remoteDataSource.checkOut(eventId, _userId);
      return Right(record);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<List<AttendanceEntity>> getAttendanceHistory() async {
    try {
      final records = await _remoteDataSource.getAttendanceHistory(_userId);
      return Right(records);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<List<EventEntity>> getMyEvents() async {
    try {
      final events = await _remoteDataSource.getMyEvents(_userId);
      return Right(events);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<Map<String, int>> getAttendanceStats() async {
    try {
      final stats = await _remoteDataSource.getAttendanceStats(_userId);
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
