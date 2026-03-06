import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../logic/event/event_bloc.dart';
import '../../logic/event/event_event.dart';
import '../../logic/event/event_state.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../models/event_model.dart';
import '../../utils/lunar_converter.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EventBloc>().add(LoadEvents());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final lunar = LunarConverter.solarToLunar(now);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            S.of(context, 'profileTitle'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          _buildProfileCard(context, isDark, lunar),
          const SizedBox(height: 20),
          _buildTodayInsight(context, isDark, now, lunar),
          const SizedBox(height: 20),
          _buildEventSummary(context, isDark),
          const SizedBox(height: 20),
          _buildCategoryBreakdown(context, isDark),
          const SizedBox(height: 20),
          _buildAchievements(context, isDark),
          const SizedBox(height: 20),
          _buildRecentActivity(context, isDark),
          const SizedBox(height: 20),
          _buildLogoutButton(context, isDark),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, bool isDark, LunarDate lunar) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final userName = authState.user?.name ?? S.of(context, 'defaultUser');
        final userEmail = authState.user?.email ?? '';
        final initial = authState.user?.avatarInitial ?? 'U';

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: AppTheme.glassmorphismDecoration(context).copyWith(
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      AppColors.gold.withValues(alpha: 0.1),
                      AppColors.navyLight.withValues(alpha: 0.6),
                    ]
                  : [
                      AppColors.gold.withValues(alpha: 0.05),
                      Colors.white.withValues(alpha: 0.9),
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.gold, AppColors.goldDark],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (userEmail.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        userEmail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.dark_mode_outlined,
                          size: 14,
                          color: AppColors.gold.withValues(alpha: 0.7),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${S.of(context, 'yearOf')} ${lunar.yearName} • ${lunar.element}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.gold.withValues(alpha: 0.8),
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${S.of(context, 'zodiacAnimal')}: ${lunar.zodiacAnimal}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTodayInsight(
    BuildContext context,
    bool isDark,
    DateTime now,
    LunarDate lunar,
  ) {
    final isAuspicious = LunarConverter.isAuspiciousDay(now);
    final moonPhase = LunarConverter.getMoonPhase(now);
    final meaning = LunarConverter.getDayMeaning(now);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.gold, size: 18),
              const SizedBox(width: 8),
              Text(
                S.of(context, 'todayInsight'),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: AppColors.gold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoTile(
                context,
                icon: Icons.wb_sunny_outlined,
                label: S.of(context, 'solarCal'),
                value: DateFormat('dd/MM/yyyy').format(now),
                color: AppColors.categoryWork,
              ),
              const SizedBox(width: 12),
              _buildInfoTile(
                context,
                icon: Icons.dark_mode_outlined,
                label: S.of(context, 'lunarCal'),
                value: lunar.fullFormatted,
                color: AppColors.gold,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoTile(
                context,
                icon: isAuspicious
                    ? Icons.wb_sunny_rounded
                    : Icons.nights_stay_rounded,
                label: S.of(context, 'statusLabel'),
                value: isAuspicious
                    ? S.of(context, 'hoangDao')
                    : S.of(context, 'hacDao'),
                color: isAuspicious
                    ? AppColors.priorityLow
                    : AppColors.priorityHigh,
              ),
              const SizedBox(width: 12),
              _buildInfoTile(
                context,
                icon: Icons.nightlight_round,
                label: S.of(context, 'moonPhase'),
                value: moonPhase,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context, 'shouldDo'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.priorityLow,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...((meaning['good'] ?? [])
                        .take(3)
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              '• $item',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        )),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context, 'shouldNot'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.priorityHigh,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...((meaning['bad'] ?? [])
                        .take(3)
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              '• $item',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      color: color.withValues(alpha: 0.8),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventSummary(BuildContext context, bool isDark) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        final events = state is EventLoaded ? state.allEvents : <EventModel>[];
        final now = DateTime.now();
        final thisMonth = events
            .where(
              (e) =>
                  e.solarDate.month == now.month &&
                  e.solarDate.year == now.year,
            )
            .length;
        final upcoming = events.where((e) => e.solarDate.isAfter(now)).length;
        final highPriority = events.where((e) => e.priority == 2).length;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassmorphismDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context, 'eventOverview'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildStatCard(
                    context,
                    value: '${events.length}',
                    label: S.of(context, 'total'),
                    icon: Icons.event_note_rounded,
                    color: AppColors.categoryWork,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    context,
                    value: '$thisMonth',
                    label: S.of(context, 'thisMonth'),
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    context,
                    value: '$upcoming',
                    label: S.of(context, 'upcoming'),
                    icon: Icons.upcoming_rounded,
                    color: AppColors.priorityLow,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    context,
                    value: '$highPriority',
                    label: S.of(context, 'highPriority'),
                    icon: Icons.priority_high_rounded,
                    color: AppColors.priorityHigh,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: color.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(BuildContext context, bool isDark) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        final events = state is EventLoaded ? state.allEvents : <EventModel>[];
        final Map<String, int> categoryCount = {};
        for (final e in events) {
          categoryCount[e.category] = (categoryCount[e.category] ?? 0) + 1;
        }

        if (categoryCount.isEmpty) {
          categoryCount[S.of(context, 'noData')] = 0;
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassmorphismDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context, 'categoryBreakdown'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 160,
                child: events.isEmpty
                    ? Center(
                        child: Text(
                          S.of(context, 'addToSeeStats'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 30,
                                sections: categoryCount.entries.map((entry) {
                                  final color = AppColors.getCategoryColor(
                                    entry.key,
                                  );
                                  final total = events.length;
                                  final percent = total > 0
                                      ? (entry.value / total * 100)
                                      : 0.0;
                                  return PieChartSectionData(
                                    value: entry.value.toDouble(),
                                    color: color,
                                    radius: 35,
                                    title: '${percent.toInt()}%',
                                    titleStyle: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 3,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: categoryCount.entries.map((entry) {
                                final color = AppColors.getCategoryColor(
                                  entry.key,
                                );
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          entry.key,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ),
                                      Text(
                                        '${entry.value}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: color,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAchievements(BuildContext context, bool isDark) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        final events = state is EventLoaded ? state.allEvents : <EventModel>[];
        final total = events.length;

        final achievements = [
          _Achievement(
            icon: Icons.emoji_events_rounded,
            title: S.of(context, 'achStart'),
            desc: S.of(context, 'achStartDesc'),
            unlocked: total >= 1,
            color: AppColors.gold,
          ),
          _Achievement(
            icon: Icons.star_rounded,
            title: S.of(context, 'achActive'),
            desc: S.of(context, 'achActiveDesc'),
            unlocked: total >= 5,
            color: AppColors.categoryWork,
          ),
          _Achievement(
            icon: Icons.workspace_premium_rounded,
            title: S.of(context, 'achPro'),
            desc: S.of(context, 'achProDesc'),
            unlocked: total >= 20,
            color: AppColors.categoryFamily,
          ),
          _Achievement(
            icon: Icons.rocket_launch_rounded,
            title: S.of(context, 'achMaster'),
            desc: S.of(context, 'achMasterDesc'),
            unlocked: total >= 50,
            color: AppColors.priorityHigh,
          ),
        ];

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassmorphismDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.gold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    S.of(context, 'achievements'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: achievements
                    .map(
                      (a) => Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: a.unlocked
                                ? a.color.withValues(alpha: 0.12)
                                : (isDark
                                      ? AppColors.navySurface
                                      : Colors.grey.shade100),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: a.unlocked
                                  ? a.color.withValues(alpha: 0.3)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                a.icon,
                                size: 24,
                                color: a.unlocked
                                    ? a.color
                                    : AppColors.textMuted.withValues(
                                        alpha: 0.3,
                                      ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                a.title,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: a.unlocked
                                      ? a.color
                                      : AppColors.textMuted.withValues(
                                          alpha: 0.4,
                                        ),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentActivity(BuildContext context, bool isDark) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        final events = state is EventLoaded ? state.allEvents : <EventModel>[];
        final recent = events.toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        final recentItems = recent.take(5).toList();

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassmorphismDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context, 'recentActivity'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (recentItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      S.of(context, 'noActivity'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                )
              else
                ...recentItems.map((event) {
                  final categoryColor = AppColors.getCategoryColor(
                    event.category,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.event_rounded,
                            size: 18,
                            color: categoryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(fontSize: 14),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                DateFormat(
                                  'dd/MM/yyyy HH:mm',
                                ).format(event.updatedAt),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            event.category,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: categoryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.priorityHigh.withValues(alpha: 0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showLogoutDialog(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.logout_rounded,
                  color: AppColors.priorityHigh.withValues(alpha: 0.8),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  S.of(context, 'logout'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.priorityHigh.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.navyMedium
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(S.of(context, 'logout')),
        content: Text(S.of(context, 'logoutConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(S.of(context, 'cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthCubit>().logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.priorityHigh,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(S.of(context, 'logout')),
          ),
        ],
      ),
    );
  }
}

class _Achievement {
  final IconData icon;
  final String title;
  final String desc;
  final bool unlocked;
  final Color color;

  const _Achievement({
    required this.icon,
    required this.title,
    required this.desc,
    required this.unlocked,
    required this.color,
  });
}
