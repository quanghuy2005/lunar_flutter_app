import 'package:equatable/equatable.dart';
import '../../models/event_model.dart';

abstract class EventEvent extends Equatable {
  const EventEvent();

  @override
  List<Object?> get props => [];
}

class LoadEvents extends EventEvent {}

class LoadEventsByDate extends EventEvent {
  final DateTime date;
  const LoadEventsByDate(this.date);

  @override
  List<Object?> get props => [date];
}

class AddEvent extends EventEvent {
  final EventModel event;
  const AddEvent(this.event);

  @override
  List<Object?> get props => [event];
}

class UpdateEvent extends EventEvent {
  final EventModel event;
  const UpdateEvent(this.event);

  @override
  List<Object?> get props => [event];
}

class DeleteEvent extends EventEvent {
  final String eventId;
  const DeleteEvent(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

class SearchEvents extends EventEvent {
  final String query;
  const SearchEvents(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterByCategory extends EventEvent {
  final String? category;
  const FilterByCategory(this.category);

  @override
  List<Object?> get props => [category];
}

class LoadEventsByDateRange extends EventEvent {
  final DateTime start;
  final DateTime end;
  const LoadEventsByDateRange(this.start, this.end);

  @override
  List<Object?> get props => [start, end];
}
