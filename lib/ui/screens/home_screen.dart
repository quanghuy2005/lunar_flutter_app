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
import '../../utils/lunar_converter.dart';
import '../../data/holidays/vietnamese_holidays.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';
import '../widgets/lucky_day_card.dart';
import '../widgets/event_stats_chart.dart';
import '../widgets/shimmer_loader.dart';
import '../widgets/search_filter_sheet.dart';
import 'event_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    context.read<EventBloc>().add(LoadEvents());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context, isDark)),
          SliverToBoxAdapter(child: _buildTodayHolidays(context, isDark)),
          SliverToBoxAdapter(child: _buildCalendar(context, isDark)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: BlocBuilder<CalendarCubit, CalendarState>(
                builder: (context, state) {
                  return LuckyDayCard(date: state.selectedDate);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: BlocBuilder<EventBloc, EventState>(
                builder: (context, state) {
                  if (state is EventLoaded) {
                    return EventStatsChart(
                      events: state.allEvents,
                      referenceDate: DateTime.now(),
                    );
                  }
                  return const ShimmerLoader(height: 200);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildUpcomingHolidays(context, isDark)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                S.of(context, 'upcomingEvents'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          _buildEventList(),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final now = DateTime.now();
    final todayLunar = LunarConverter.solarToLunar(now);
    final lang = context.read<SettingsCubit>().state.language;
    final locale = lang == 'vi' ? 'vi' : 'en';
    final greeting = lang == 'vi' ? 'Xin chào! 👋' : 'Hello! 👋';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.gold, AppColors.goldDark],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.navyDark,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(greeting, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  '${DateFormat('EEEE, dd/MM/yyyy', locale).format(now)}'
                  ' • ${lang == 'vi' ? 'Âm' : 'Lunar'}: ${todayLunar.formatted}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.gold.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => BlocProvider.value(
                  value: context.read<EventBloc>(),
                  child: BlocProvider.value(
                    value: context.read<SettingsCubit>(),
                    child: const SearchFilterSheet(),
                  ),
                ),
              );
            },
            icon: Icon(
              Icons.search_rounded,
              color: isDark
                  ? AppColors.textSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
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
                : [];

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                  leftChevronIcon: Icon(
                    Icons.chevron_left,
                    color: AppColors.gold,
                    size: 28,
                  ),
                  rightChevronIcon: Icon(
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
                  : (isDark
                        ? AppColors.textPrimary
                        : AppColors.lightTextPrimary),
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
    );
  }

  Widget _buildEventList() {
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
          final upcoming = state.events
              .where((e) {
                return e.solarDate.isAfter(
                  DateTime.now().subtract(const Duration(days: 1)),
                );
              })
              .take(5)
              .toList();

          if (upcoming.isEmpty) {
            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: 48,
                      color: AppColors.textMuted.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      S.of(context, 'noEvents'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.of(context, 'tapToAdd'),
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
                final event = upcoming[index];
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
              }, childCount: upcoming.length),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }

  Widget _buildTodayHolidays(BuildContext context, bool isDark) {
    final now = DateTime.now();
    final todayHolidays = VietnameseHolidays.getHolidaysForDate(now);
    if (todayHolidays.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.glassmorphismDecoration(context).copyWith(
          gradient: LinearGradient(
            colors: [
              AppColors.gold.withValues(alpha: 0.12),
              AppColors.navyLight.withValues(alpha: 0.5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.celebration_rounded,
                  color: AppColors.gold,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  S.of(context, 'today'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...todayHolidays.map(
              (match) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _getTypeColor(
                          match.holiday.type,
                        ).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        VietnameseHolidays.getTypeLabel(match.holiday.type),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: _getTypeColor(match.holiday.type),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            match.holiday.name,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            match.holiday.description,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (match.holiday.isDayOff)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.priorityHigh.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          S.of(context, 'dayOff'),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.priorityHigh,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingHolidays(BuildContext context, bool isDark) {
    final upcoming = VietnameseHolidays.getUpcomingHolidays(
      DateTime.now().add(const Duration(days: 1)),
      count: 8,
    );
    if (upcoming.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.glassmorphismDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.event_note_rounded,
                  color: AppColors.gold,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  S.of(context, 'upcomingHolidays'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...upcoming.map((match) {
              final daysUntil = match.solarDate
                  .difference(
                    DateTime(
                      DateTime.now().year,
                      DateTime.now().month,
                      DateTime.now().day,
                    ),
                  )
                  .inDays;
              final typeColor = _getTypeColor(match.holiday.type);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: typeColor.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${match.solarDate.day}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: typeColor,
                            ),
                          ),
                          Text(
                            'T${match.solarDate.month}',
                            style: TextStyle(
                              fontSize: 8,
                              color: typeColor.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  match.holiday.name,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (match.holiday.isLunar)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.gold.withValues(
                                      alpha: 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'ÂL',
                                    style: TextStyle(
                                      fontSize: 8,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            match.holiday.description,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      children: [
                        Text(
                          '$daysUntil',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: typeColor,
                          ),
                        ),
                        Text(
                          S.of(context, 'days'),
                          style: TextStyle(
                            fontSize: 9,
                            color: typeColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(HolidayType type) {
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
}
