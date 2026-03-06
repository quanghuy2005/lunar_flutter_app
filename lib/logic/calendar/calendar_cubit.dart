import 'package:flutter_bloc/flutter_bloc.dart';
import 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit() : super(CalendarState());

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
  }

  void changeMonth(DateTime month) {
    emit(state.copyWith(focusedMonth: month));
  }
}
