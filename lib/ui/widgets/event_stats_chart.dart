import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../../models/event_model.dart';
import '../../l10n/app_strings.dart';

class EventStatsChart extends StatelessWidget {
  final List<EventModel> events;
  final DateTime referenceDate;

  const EventStatsChart({
    super.key,
    required this.events,
    required this.referenceDate,
  });

  @override
  Widget build(BuildContext context) {
    final data = _buildChartData();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.of(context, 'eventStats'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  S.of(context, 'last7Days'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: () {
                  final maxVal = data
                      .map((e) => e.toDouble())
                      .reduce((a, b) => a > b ? a : b);
                  return maxVal == 0 ? 5.0 : (maxVal + 2).toDouble();
                }(),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final day = referenceDate.subtract(
                        Duration(days: 6 - group.x.toInt()),
                      );
                      return BarTooltipItem(
                        '${day.day}/${day.month}\n${rod.toY.toInt()} ${S.of(context, 'eventsCount')}',
                        const TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final day = referenceDate.subtract(
                          Duration(days: 6 - value.toInt()),
                        );
                        final labels = [
                          'CN',
                          'T2',
                          'T3',
                          'T4',
                          'T5',
                          'T6',
                          'T7',
                        ];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            labels[day.weekday % 7],
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(7, (index) {
                  final hasEvents = data[index] > 0;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: data[index].toDouble(),
                        gradient: hasEvents
                            ? const LinearGradient(
                                colors: [AppColors.gold, AppColors.goldLight],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              )
                            : null,
                        color: hasEvents ? null : AppColors.navySurface,
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<int> _buildChartData() {
    final List<int> counts = List.filled(7, 0);
    for (int i = 0; i < 7; i++) {
      final day = referenceDate.subtract(Duration(days: 6 - i));
      counts[i] = events
          .where(
            (e) =>
                e.solarDate.year == day.year &&
                e.solarDate.month == day.month &&
                e.solarDate.day == day.day,
          )
          .length;
    }
    return counts;
  }
}
