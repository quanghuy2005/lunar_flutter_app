import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../logic/event/event_bloc.dart';
import '../../logic/event/event_event.dart';
import '../../logic/event/event_state.dart';
import '../../logic/calendar/calendar_cubit.dart';
import '../../logic/calendar/calendar_state.dart';
import '../../logic/settings/settings_cubit.dart';
import '../../models/event_model.dart';
import '../../utils/lunar_converter.dart';
import '../../data/holidays/vietnamese_holidays.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';
import '../widgets/category_chips.dart';
import '../widgets/shimmer_loader.dart';
import 'event_detail_screen.dart';
import 'event_editor_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  final TextEditingController _searchController = TextEditingController();
  String? _activeCategory;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    context.read<EventBloc>().add(LoadEvents());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          _buildAppBar(context, isDark),
          if (_isSearching) _buildSearchBar(context, isDark),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildCalendar(context, isDark)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: CategoryChips(
                      selectedCategory: _activeCategory,
                      onSelected: (cat) {
                        setState(() => _activeCategory = cat);
                        if (cat == null) {
                          context.read<EventBloc>().add(LoadEvents());
                        } else {
                          context.read<EventBloc>().add(FilterByCategory(cat));
                        }
                      },
                      includeAll: true,
                    ),
                  ),
                ),
                _buildSelectedDateHeader(context),
                _buildAgendaList(context, isDark),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Row(
        children: [
          Text(
            S.of(context, 'eventCalendar'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              setState(() => _isSearching = !_isSearching);
              if (!_isSearching) {
                _searchController.clear();
                context.read<EventBloc>().add(LoadEvents());
              }
            },
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              color: AppColors.gold,
            ),
          ),
          IconButton(
            onPressed: () {
              final today = DateTime.now();
              context.read<CalendarCubit>().selectDate(today);
              context.read<CalendarCubit>().changeMonth(today);
              context.read<EventBloc>().add(LoadEventsByDate(today));
            },
            icon: const Icon(Icons.today_rounded, color: AppColors.gold),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: S.of(context, 'searchEvents'),
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    context.read<EventBloc>().add(LoadEvents());
                    setState(() {});
                  },
                )
              : null,
        ),
        onChanged: (query) {
          context.read<EventBloc>().add(SearchEvents(query));
          setState(() {});
        },
      ),
    );
  }

  Widget _buildCalendar(BuildContext context, bool isDark) {
    return BlocBuilder<CalendarCubit, CalendarState>(
      builder: (context, calState) {
        return BlocBuilder<EventBloc, EventState>(
          builder: (context, eventState) {
            final events = eventState is EventLoaded
                ? eventState.allEvents
                : <EventModel>[];

            return Container(
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              decoration: AppTheme.glassmorphismDecoration(context),
              child: TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2100, 12, 31),
                focusedDay: calState.focusedMonth,
                selectedDayPredicate: (day) =>
                    isSameDay(day, calState.selectedDate),
                calendarFormat: _calendarFormat,
                locale: context.read<SettingsCubit>().state.language == 'vi'
                    ? 'vi'
                    : 'en',
                startingDayOfWeek: StartingDayOfWeek.monday,
                onDaySelected: (selectedDay, focusedDay) {
                  context.read<CalendarCubit>().selectDate(selectedDay);
                  context.read<CalendarCubit>().changeMonth(focusedDay);
                  context.read<EventBloc>().add(LoadEventsByDate(selectedDay));
                },
                onFormatChanged: (format) {
                  setState(() => _calendarFormat = format);
                },
                onPageChanged: (focusedDay) {
                  context.read<CalendarCubit>().changeMonth(focusedDay);
                },
                eventLoader: (day) {
                  return events
                      .where(
                        (e) =>
                            e.solarDate.year == day.year &&
                            e.solarDate.month == day.month &&
                            e.solarDate.day == day.day,
                      )
                      .toList();
                },
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final lunar = LunarConverter.solarToLunar(day);
                    return _buildDayCell(
                      context,
                      day,
                      lunar,
                      false,
                      false,
                      isDark,
                    );
                  },
                  selectedBuilder: (context, day, focusedDay) {
                    final lunar = LunarConverter.solarToLunar(day);
                    return _buildDayCell(
                      context,
                      day,
                      lunar,
                      true,
                      false,
                      isDark,
                    );
                  },
                  todayBuilder: (context, day, focusedDay) {
                    final lunar = LunarConverter.solarToLunar(day);
                    return _buildDayCell(
                      context,
                      day,
                      lunar,
                      false,
                      true,
                      isDark,
                    );
                  },
                  outsideBuilder: (context, day, focusedDay) {
                    return Center(
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                          fontSize: 14,
                        ),
                      ),
                    );
                  },
                  markerBuilder: (context, day, events) {
                    if (events.isEmpty) return const SizedBox.shrink();
                    return Positioned(
                      bottom: 2,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          events.length > 3 ? 3 : events.length,
                          (i) => Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonShowsNext: false,
                  titleTextStyle: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimary
                        : AppColors.lightTextPrimary,
                  ),
                  leftChevronIcon: const Icon(
                    Icons.chevron_left,
                    color: AppColors.gold,
                    size: 28,
                  ),
                  rightChevronIcon: const Icon(
                    Icons.chevron_right,
                    color: AppColors.gold,
                    size: 28,
                  ),
                  formatButtonTextStyle: const TextStyle(
                    color: AppColors.navyDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  formatButtonDecoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textMuted
                        : AppColors.lightTextSecondary,
                  ),
                  weekendStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.gold.withValues(alpha: 0.6),
                  ),
                ),
                calendarStyle: const CalendarStyle(
                  outsideDaysVisible: false,
                  cellMargin: EdgeInsets.all(3),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDayCell(
    BuildContext context,
    DateTime day,
    LunarDate lunar,
    bool isSelected,
    bool isToday,
    bool isDark,
  ) {
    final holidays = VietnameseHolidays.getHolidaysForDate(day);
    final hasHoliday = holidays.isNotEmpty;
    final hasPublicHoliday = holidays.any((h) => h.holiday.isDayOff);

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        gradient: isSelected
            ? const LinearGradient(colors: [AppColors.gold, AppColors.goldDark])
            : null,
        color: isToday && !isSelected
            ? AppColors.gold.withValues(alpha: 0.15)
            : null,
        borderRadius: BorderRadius.circular(10),
        border: isToday && !isSelected
            ? Border.all(color: AppColors.gold.withValues(alpha: 0.5))
            : hasPublicHoliday && !isSelected
            ? Border.all(color: AppColors.priorityHigh.withValues(alpha: 0.3))
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected || isToday
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: isSelected
                  ? AppColors.navyDark
                  : isToday
                  ? AppColors.gold
                  : hasPublicHoliday
                  ? AppColors.priorityHigh
                  : (isDark
                        ? AppColors.textPrimary
                        : AppColors.lightTextPrimary),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasHoliday && !isSelected)
                Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(right: 1),
                  decoration: BoxDecoration(
                    color: hasPublicHoliday
                        ? AppColors.priorityHigh
                        : AppColors.categoryFamily,
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                '${lunar.day}',
                style: TextStyle(
                  fontSize: 8,
                  color: isSelected
                      ? AppColors.navyDark.withValues(alpha: 0.7)
                      : AppColors.gold.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayStatusBadge(DateTime date) {
    final info = LunarConverter.getDayInfo(date);
    final isGood = info.isHoangDao;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isGood
                ? AppColors.gold.withValues(alpha: 0.15)
                : Colors.grey.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isGood
                  ? AppColors.gold.withValues(alpha: 0.4)
                  : Colors.grey.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            isGood
                ? S.of(context, 'auspiciousDay')
                : S.of(context, 'inauspiciousDay'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isGood ? AppColors.gold : Colors.grey,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${info.dayCanChi} • ${info.starName}',
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textMuted.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedDateHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: BlocBuilder<CalendarCubit, CalendarState>(
        builder: (context, state) {
          final lunar = state.lunarDate;
          final holidays = VietnameseHolidays.getHolidaysForDate(
            state.selectedDate,
          );
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.glassmorphismDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.gold, AppColors.goldDark],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${state.selectedDate.day}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navyDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat(
                                'EEEE, dd/MM/yyyy',
                                'vi',
                              ).format(state.selectedDate),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${S.of(context, 'lunarCal')}: ${lunar.fullFormatted} • ${lunar.yearName} • ${state.moonPhase}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.gold.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EventEditorScreen(
                                preselectedDate: state.selectedDate,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.add_circle_rounded,
                          color: AppColors.gold,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildDayStatusBadge(state.selectedDate),
                  if (holidays.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Divider(
                      color: AppColors.gold.withValues(alpha: 0.15),
                      height: 1,
                    ),
                    const SizedBox(height: 10),
                    ...holidays.map(
                      (match) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getHolidayTypeColor(
                                  match.holiday.type,
                                ).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                VietnameseHolidays.getTypeLabel(
                                  match.holiday.type,
                                ),
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600,
                                  color: _getHolidayTypeColor(
                                    match.holiday.type,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '✨ ${match.holiday.name}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.gold,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (match.holiday.isDayOff)
                              const Text(
                                '🏠 Nghỉ',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.priorityHigh,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getHolidayTypeColor(HolidayType type) {
    switch (type) {
      case HolidayType.publicHoliday:
        return AppColors.priorityHigh;
      case HolidayType.traditionalLunar:
        return AppColors.gold;
      case HolidayType.internationalDay:
        return AppColors.categoryWork;
      case HolidayType.cultural:
        return AppColors.categoryFamily;
    }
  }

  Widget _buildAgendaList(BuildContext context, bool isDark) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        if (state is EventLoading) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ShimmerLoader.listLoader(itemCount: 3),
            ),
          );
        }

        if (state is EventLoaded) {
          final events = state.events;

          if (events.isEmpty) {
            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy_rounded,
                      size: 48,
                      color: AppColors.textMuted.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isSearching
                          ? S.of(context, 'noSearchResults')
                          : S.of(context, 'noEventsForDay'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isSearching
                          ? S.of(context, 'tryOtherKeyword')
                          : S.of(context, 'tapToAddEvent'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }

          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final event = events[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: EventCard(
                    event: event,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(event: event),
                        ),
                      );
                    },
                  ),
                );
              }, childCount: events.length),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }
}
