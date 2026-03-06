import 'package:equatable/equatable.dart';
import '../../models/event_model.dart';

abstract class EventState extends Equatable {
  const EventState();

  @override
  List<Object?> get props => [];
}

class EventInitial extends EventState {}

class EventLoading extends EventState {}

class EventLoaded extends EventState {
  final List<EventModel> events;
  final List<EventModel> allEvents;
  final String? activeCategory;
  final String? searchQuery;

  const EventLoaded({
    required this.events,
    required this.allEvents,
    this.activeCategory,
    this.searchQuery,
  });

  @override
  List<Object?> get props => [events, allEvents, activeCategory, searchQuery];
}

class EventError extends EventState {
  final String message;
  const EventError(this.message);

  @override
  List<Object?> get props => [message];
}
