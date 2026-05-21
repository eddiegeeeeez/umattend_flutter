import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/entities/attendance_entity.dart';
import 'service_providers.dart';

/// Events list state
class EventsState {
  final List<EventEntity> events;
  final bool isLoading;
  final String? error;
  final EventStatus? filterStatus;

  const EventsState({
    this.events = const [],
    this.isLoading = false,
    this.error,
    this.filterStatus,
  });

  EventsState copyWith({
    List<EventEntity>? events,
    bool? isLoading,
    String? error,
    EventStatus? filterStatus,
    bool clearFilter = false,
  }) {
    return EventsState(
      events: events ?? this.events,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      filterStatus: clearFilter ? null : (filterStatus ?? this.filterStatus),
    );
  }

  List<EventEntity> get filteredEvents {
    if (filterStatus == null) return events;
    return events.where((e) => e.status == filterStatus).toList();
  }
}

/// Events state notifier
class EventsNotifier extends StateNotifier<EventsState> {
  final Ref _ref;

  EventsNotifier(this._ref) : super(const EventsState()) {
    loadEvents();
  }

  /// Load all events
  Future<void> loadEvents() async {
    state = state.copyWith(isLoading: true, error: null);

    final repo = _ref.read(eventRepositoryProvider);
    final result = await repo.getEvents(status: state.filterStatus);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (events) {
        state = state.copyWith(isLoading: false, events: events);
      },
    );
  }

  /// Set status filter and reload
  Future<void> setFilter(EventStatus? status) async {
    if (status == null) {
      state = state.copyWith(clearFilter: true);
    } else {
      state = state.copyWith(filterStatus: status);
    }
    await loadEvents();
  }

  /// Create a new event
  Future<bool> createEvent({
    required String title,
    String? description,
    required String venue,
    required DateTime startDate,
    required DateTime endDate,
    int? capacity,
  }) async {
    final repo = _ref.read(eventRepositoryProvider);
    final result = await repo.createEvent(
      title: title,
      description: description,
      venue: venue,
      startDate: startDate,
      endDate: endDate,
      capacity: capacity,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (event) {
        state = state.copyWith(
          events: [event, ...state.events],
        );
        return true;
      },
    );
  }

  /// Delete an event
  Future<bool> deleteEvent(String id) async {
    final repo = _ref.read(eventRepositoryProvider);
    final result = await repo.deleteEvent(id);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          events: state.events.where((e) => e.id != id).toList(),
        );
        return true;
      },
    );
  }

  /// Refresh events
  Future<void> refresh() => loadEvents();
}

/// Events list provider
final eventsProvider = StateNotifierProvider<EventsNotifier, EventsState>((ref) {
  return EventsNotifier(ref);
});

/// Single event detail provider
final eventDetailProvider = FutureProvider.family<EventEntity?, String>((ref, eventId) async {
  final repo = ref.watch(eventRepositoryProvider);
  final result = await repo.getEventById(eventId);
  return result.fold((failure) => null, (event) => event);
});

/// Attendance history provider
final attendanceHistoryProvider = FutureProvider<List<AttendanceEntity>>((ref) async {
  final repo = ref.watch(eventRepositoryProvider);
  final result = await repo.getAttendanceHistory();
  return result.fold((failure) => [], (records) => records);
});

/// Attendance stats provider
final attendanceStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repo = ref.watch(eventRepositoryProvider);
  final result = await repo.getAttendanceStats();
  return result.fold(
    (failure) => {'total': 0, 'checked_in': 0, 'checked_out': 0},
    (stats) => stats,
  );
});
