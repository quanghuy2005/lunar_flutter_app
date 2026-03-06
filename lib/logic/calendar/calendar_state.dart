import 'package:equatable/equatable.dart';
import '../../utils/lunar_converter.dart';

class CalendarState extends Equatable {
  final DateTime selectedDate;
  final DateTime focusedMonth;
  final LunarDate lunarDate;
  final String moonPhase;

  CalendarState({DateTime? selectedDate, DateTime? focusedMonth})
    : selectedDate = selectedDate ?? DateTime.now(),
      focusedMonth = focusedMonth ?? DateTime.now(),
      lunarDate = LunarConverter.solarToLunar(selectedDate ?? DateTime.now()),
      moonPhase = LunarConverter.getMoonPhase(selectedDate ?? DateTime.now());

  CalendarState copyWith({DateTime? selectedDate, DateTime? focusedMonth}) {
    return CalendarState(
      selectedDate: selectedDate ?? this.selectedDate,
      focusedMonth: focusedMonth ?? this.focusedMonth,
    );
  }

  @override
  List<Object?> get props => [selectedDate, focusedMonth, lunarDate, moonPhase];
}
