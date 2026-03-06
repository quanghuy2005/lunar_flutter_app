import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../logic/event/event_bloc.dart';
import '../../logic/event/event_event.dart';
import '../../models/event_model.dart';
import '../../utils/lunar_converter.dart';
import '../../utils/constants.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'event_editor_screen.dart';

class EventDetailScreen extends StatelessWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final info = LunarConverter.getDayInfo(event.solarDate);
    final lunar = info.lunarDate;
    final dayMeaning = {'good': info.goodActivities, 'bad': info.badActivities};
    final categoryColor = AppColors.getCategoryColor(event.category);
    final priorityColor = AppColors.getPriorityColor(event.priority);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'event_${event.id}',
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        categoryColor,
                        categoryColor.withValues(alpha: 0.6),
                        isDark ? AppColors.navyDark : AppColors.lightSurface,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 20,
                        top: 60,
                        child: Icon(
                          Icons.dark_mode_rounded,
                          size: 80,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        bottom: 40,
                        right: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                event.category,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              event.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateInfoCard(context, lunar, info, isDark),
                  const SizedBox(height: 16),
                  _buildLunarMeaningCard(context, dayMeaning, isDark),
                  const SizedBox(height: 16),
                  _buildDetailsCard(context, priorityColor, isDark),
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildDescriptionCard(context, isDark),
                  ],
                  if (event.reminderMinutes > 0) ...[
                    const SizedBox(height: 16),
                    _buildReminderCard(context, isDark),
                  ],
                  const SizedBox(height: 32),
                  _buildActionButtons(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateInfoCard(
    BuildContext context,
    LunarDate lunar,
    DayInfo info,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDateColumn(
                  context,
                  icon: Icons.wb_sunny_outlined,
                  label: S.of(context, 'solarDate'),
                  value: DateFormat('dd/MM/yyyy').format(event.solarDate),
                  subValue: DateFormat('EEEE', 'vi').format(event.solarDate),
                  color: AppColors.categoryWork,
                ),
              ),
              Container(
                width: 1,
                height: 60,
                color: isDark
                    ? AppColors.textMuted.withValues(alpha: 0.2)
                    : Colors.grey.shade300,
              ),
              Expanded(
                child: _buildDateColumn(
                  context,
                  icon: Icons.dark_mode_outlined,
                  label: S.of(context, 'lunarDate'),
                  value: lunar.fullFormatted,
                  subValue: lunar.yearName,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (event.isRecurring) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.repeat_rounded,
                    color: AppColors.gold,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _recurrenceLabel(context, event),
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Divider(
            color: isDark
                ? AppColors.gold.withValues(alpha: 0.1)
                : Colors.grey.shade200,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoChip(
                context,
                label: 'Hành',
                value: lunar.element,
                color: AppColors.gold,
              ),
              _buildInfoChip(
                context,
                label: 'Tuổi',
                value: lunar.zodiacAnimal,
                color: AppColors.goldLight,
              ),
              _buildInfoChip(
                context,
                label: 'Pha trăng',
                value: info.moonPhase,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(
            color: isDark
                ? AppColors.gold.withValues(alpha: 0.1)
                : Colors.grey.shade200,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoChip(
                context,
                label: 'Can Chi',
                value: info.dayCanChi,
                color: AppColors.gold,
              ),
              _buildInfoChip(
                context,
                label: 'Trực',
                value: info.trucName,
                color: AppColors.goldLight,
              ),
              _buildInfoChip(
                context,
                label: info.isHoangDao ? '✨ Hoàng Đạo' : '🌑 Hắc Đạo',
                value: info.starName,
                color: info.isHoangDao
                    ? AppColors.priorityLow
                    : AppColors.priorityHigh,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateColumn(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required String subValue,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: color.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(subValue, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildInfoChip(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildLunarMeaningCard(
    BuildContext context,
    Map<String, List<String>> meaning,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphismDecoration(context).copyWith(
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.gold, size: 18),
              const SizedBox(width: 8),
              Text(
                'Ý nghĩa ngày Âm lịch',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: AppColors.gold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMeaningList(
            context,
            title: S.of(context, 'shouldDo'),
            items: meaning['good'] ?? [],
            icon: Icons.check_circle_rounded,
            color: AppColors.priorityLow,
          ),
          const SizedBox(height: 12),
          _buildMeaningList(
            context,
            title: S.of(context, 'shouldNotDo'),
            items: meaning['bad'] ?? [],
            icon: Icons.cancel_rounded,
            color: AppColors.priorityHigh,
          ),
        ],
      ),
    );
  }

  Widget _buildMeaningList(
    BuildContext context, {
    required String title,
    required List<String> items,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: items
              .map(
                (item) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 14, color: color),
                    const SizedBox(width: 4),
                    Text(item, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildDetailsCard(
    BuildContext context,
    Color priorityColor,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: priorityColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    AppConstants.priorities[event.priority],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: priorityColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.getCategoryColor(
                      event.category,
                    ).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    event.category,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getCategoryColor(event.category),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            DateFormat('HH:mm').format(event.solarDate),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.gold),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context, 'eventDetail'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            event.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(BuildContext context, bool isDark) {
    final label = event.reminderMinutes >= 1440
        ? '${event.reminderMinutes ~/ 1440} ngày trước'
        : event.reminderMinutes >= 60
        ? '${event.reminderMinutes ~/ 60} giờ trước'
        : '${event.reminderMinutes} phút trước';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Row(
        children: [
          Icon(
            Icons.notifications_active_rounded,
            color: AppColors.gold,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            'Thông báo: $label',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => EventEditorScreen(event: event),
                ),
              );
            },
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Chỉnh sửa'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showDeleteDialog(context),
            icon: const Icon(Icons.delete_rounded),
            label: Text(S.of(context, 'delete')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.priorityHigh,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc chắn muốn xóa sự kiện "${event.title}"?\n\nHành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<EventBloc>().add(DeleteEvent(event.id));
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Đã xóa sự kiện'),
                  backgroundColor: AppColors.priorityHigh.withValues(
                    alpha: 0.9,
                  ),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.priorityHigh,
            ),
            child: Text(
              S.of(context, 'delete'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _recurrenceLabel(BuildContext context, EventModel event) {
    final labels = {
      RecurrenceType.daily: S.of(context, 'recurrenceDaily'),
      RecurrenceType.weekly: S.of(context, 'recurrenceWeekly'),
      RecurrenceType.monthly: S.of(context, 'recurrenceMonthly'),
      RecurrenceType.yearly: S.of(context, 'recurrenceYearly'),
      RecurrenceType.lunarYearly: S.of(context, 'recurrenceLunarYearly'),
    };
    return labels[event.recurrenceType] ?? '';
  }
}
