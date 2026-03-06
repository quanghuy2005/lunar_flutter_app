import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/event_repository.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/widget_service.dart';
import 'event_event.dart';
import 'event_state.dart';

class EventBloc extends Bloc<EventEvent, EventState> {
  final EventRepository _repository;
  final NotificationService _notificationService;

  EventBloc({
    required EventRepository repository,
    required NotificationService notificationService,
  }) : _repository = repository,
       _notificationService = notificationService,
       super(EventInitial()) {
    on<LoadEvents>(_onLoadEvents);
    on<LoadEventsByDate>(_onLoadEventsByDate);
    on<LoadEventsByDateRange>(_onLoadEventsByDateRange);
    on<AddEvent>(_onAddEvent);
    on<UpdateEvent>(_onUpdateEvent);
    on<DeleteEvent>(_onDeleteEvent);
    on<SearchEvents>(_onSearchEvents);
    on<FilterByCategory>(_onFilterByCategory);
  }

  Future<void> _onLoadEvents(LoadEvents event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      final events = await _repository.getAllEvents();
      emit(EventLoaded(events: events, allEvents: events));
      WidgetService.updateWidget(events: events);
    } catch (e) {
      emit(EventError('Không thể tải sự kiện: $e'));
    }
  }

  Future<void> _onLoadEventsByDate(
    LoadEventsByDate event,
    Emitter<EventState> emit,
  ) async {
    emit(EventLoading());
    try {
      final events = await _repository.getEventsByDate(event.date);
      final allEvents = await _repository.getAllEvents();
      emit(EventLoaded(events: events, allEvents: allEvents));
    } catch (e) {
      emit(EventError('Không thể tải sự kiện: $e'));
    }
  }

  Future<void> _onLoadEventsByDateRange(
    LoadEventsByDateRange event,
    Emitter<EventState> emit,
  ) async {
    emit(EventLoading());
    try {
      final events = await _repository.getEventsByDateRange(
        event.start,
        event.end,
      );
      final allEvents = await _repository.getAllEvents();
      emit(EventLoaded(events: events, allEvents: allEvents));
    } catch (e) {
      emit(EventError('Không thể tải sự kiện: $e'));
    }
  }

  Future<void> _onAddEvent(AddEvent event, Emitter<EventState> emit) async {
    try {
      await _repository.insertEvent(event.event);
      await _notificationService.scheduleEventReminder(event.event);
      add(LoadEvents());
    } catch (e) {
      emit(EventError('Không thể tạo sự kiện: $e'));
    }
  }

  Future<void> _onUpdateEvent(
    UpdateEvent event,
    Emitter<EventState> emit,
  ) async {
    try {
      await _repository.updateEvent(event.event);
      await _notificationService.cancelEventReminder(event.event.id);
      await _notificationService.scheduleEventReminder(event.event);
      add(LoadEvents());
    } catch (e) {
      emit(EventError('Không thể cập nhật sự kiện: $e'));
    }
  }

  Future<void> _onDeleteEvent(
    DeleteEvent event,
    Emitter<EventState> emit,
  ) async {
    try {
      await _notificationService.cancelEventReminder(event.eventId);
      await _repository.deleteEvent(event.eventId);
      add(LoadEvents());
    } catch (e) {
      emit(EventError('Không thể xóa sự kiện: $e'));
    }
  }

  Future<void> _onSearchEvents(
    SearchEvents event,
    Emitter<EventState> emit,
  ) async {
    emit(EventLoading());
    try {
      final List events;
      if (event.query.isEmpty) {
        events = await _repository.getAllEvents();
      } else {
        events = await _repository.searchEvents(event.query);
      }
      final allEvents = await _repository.getAllEvents();
      emit(
        EventLoaded(
          events: List.from(events),
          allEvents: allEvents,
          searchQuery: event.query.isEmpty ? null : event.query,
        ),
      );
    } catch (e) {
      emit(EventError('Lỗi tìm kiếm: $e'));
    }
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<EventState> emit,
  ) async {
    emit(EventLoading());
    try {
      final List events;
      if (event.category == null) {
        events = await _repository.getAllEvents();
      } else {
        events = await _repository.getEventsByCategory(event.category!);
      }
      final allEvents = await _repository.getAllEvents();
      emit(
        EventLoaded(
          events: List.from(events),
          allEvents: allEvents,
          activeCategory: event.category,
        ),
      );
    } catch (e) {
      emit(EventError('Lỗi lọc sự kiện: $e'));
    }
  }
}
