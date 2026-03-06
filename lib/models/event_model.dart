import 'package:equatable/equatable.dart';

enum RecurrenceType { none, daily, weekly, monthly, yearly, lunarYearly }

class EventModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime solarDate;
  final String lunarDate;
  final String category;
  final int priority;
  final int reminderMinutes;
  final RecurrenceType recurrenceType;
  final int recurrenceInterval;
  final DateTime? recurrenceEndDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.solarDate,
    required this.lunarDate,
    required this.category,
    required this.priority,
    required this.reminderMinutes,
    this.recurrenceType = RecurrenceType.none,
    this.recurrenceInterval = 1,
    this.recurrenceEndDate,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isRecurring => recurrenceType != RecurrenceType.none;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'solar_date': solarDate.toIso8601String(),
      'lunar_date': lunarDate,
      'category': category,
      'priority': priority,
      'reminder_minutes': reminderMinutes,
      'recurrence_type': recurrenceType.index,
      'recurrence_interval': recurrenceInterval,
      'recurrence_end_date': recurrenceEndDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      solarDate: DateTime.parse(map['solar_date'] as String),
      lunarDate: map['lunar_date'] as String? ?? '',
      category: map['category'] as String? ?? 'Khác',
      priority: map['priority'] as int? ?? 1,
      reminderMinutes: map['reminder_minutes'] as int? ?? 0,
      recurrenceType:
          RecurrenceType.values[(map['recurrence_type'] as int?) ?? 0],
      recurrenceInterval: map['recurrence_interval'] as int? ?? 1,
      recurrenceEndDate: map['recurrence_end_date'] != null
          ? DateTime.parse(map['recurrence_end_date'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? solarDate,
    String? lunarDate,
    String? category,
    int? priority,
    int? reminderMinutes,
    RecurrenceType? recurrenceType,
    int? recurrenceInterval,
    DateTime? recurrenceEndDate,
    bool clearRecurrenceEnd = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      solarDate: solarDate ?? this.solarDate,
      lunarDate: lunarDate ?? this.lunarDate,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      recurrenceEndDate: clearRecurrenceEnd
          ? null
          : (recurrenceEndDate ?? this.recurrenceEndDate),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Generate next N occurrences of this recurring event
  List<DateTime> getOccurrences({int count = 12}) {
    if (!isRecurring) return [solarDate];

    final occurrences = <DateTime>[];
    var current = solarDate;
    final limit =
        recurrenceEndDate ?? DateTime.now().add(const Duration(days: 365));

    for (var i = 0; i < count && !current.isAfter(limit); i++) {
      occurrences.add(current);
      current = _nextOccurrence(current);
    }
    return occurrences;
  }

  DateTime _nextOccurrence(DateTime from) {
    switch (recurrenceType) {
      case RecurrenceType.daily:
        return from.add(Duration(days: recurrenceInterval));
      case RecurrenceType.weekly:
        return from.add(Duration(days: 7 * recurrenceInterval));
      case RecurrenceType.monthly:
        var next = DateTime(
          from.year,
          from.month + recurrenceInterval,
          from.day,
          from.hour,
          from.minute,
        );
        if (next.month > 12) {
          final addYears = (next.month - 1) ~/ 12;
          next = DateTime(
            next.year + addYears,
            ((next.month - 1) % 12) + 1,
            from.day,
            from.hour,
            from.minute,
          );
        }
        return next;
      case RecurrenceType.yearly:
      case RecurrenceType.lunarYearly:
        return DateTime(
          from.year + recurrenceInterval,
          from.month,
          from.day,
          from.hour,
          from.minute,
        );
      case RecurrenceType.none:
        return from;
    }
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    solarDate,
    lunarDate,
    category,
    priority,
    reminderMinutes,
    recurrenceType,
    recurrenceInterval,
    recurrenceEndDate,
    createdAt,
    updatedAt,
  ];
}
