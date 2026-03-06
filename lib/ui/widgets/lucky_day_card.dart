import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../../utils/lunar_converter.dart';
import '../../l10n/app_strings.dart';

class LuckyDayCard extends StatelessWidget {
  final DateTime date;

  const LuckyDayCard({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final info = LunarConverter.getDayInfo(date);
    final desc = LunarConverter.getHoangDaoDescription(
      info.isHoangDao,
      info.starName,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphismDecoration(context).copyWith(
        gradient: LinearGradient(
          colors: info.isHoangDao
              ? [
                  AppColors.gold.withValues(alpha: 0.15),
                  AppColors.navyLight.withValues(alpha: 0.6),
                ]
              : [
                  AppColors.navyLight.withValues(alpha: 0.6),
                  AppColors.navySurface.withValues(alpha: 0.4),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: info.isHoangDao
              ? AppColors.gold.withValues(alpha: 0.3)
              : AppColors.textMuted.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: info.isHoangDao
                        ? [AppColors.gold, AppColors.goldDark]
                        : [AppColors.textMuted, AppColors.navySurface],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: info.isHoangDao
                      ? [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.4),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  info.isHoangDao
                      ? Icons.wb_sunny_rounded
                      : Icons.nights_stay_rounded,
                  color: info.isHoangDao
                      ? AppColors.navyDark
                      : AppColors.textSecondary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.isHoangDao
                          ? S.of(context, 'hoangDaoDay')
                          : S.of(context, 'hacDaoDay'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: info.isHoangDao
                            ? AppColors.gold
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${info.starName} • ${S.of(context, 'trucLabel')} ${info.trucName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: info.isHoangDao
                            ? AppColors.gold.withValues(alpha: 0.85)
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: info.isHoangDao
                  ? AppColors.gold.withValues(alpha: 0.06)
                  : AppColors.navySurface.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: info.isHoangDao
                    ? AppColors.gold.withValues(alpha: 0.15)
                    : AppColors.textMuted.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 13,
                            color: AppColors.gold,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${S.of(context, 'canChiLabel')} ${info.dayCanChi}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.gold.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 16,
                  width: 1,
                  color: AppColors.textMuted.withValues(alpha: 0.2),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.dark_mode_outlined,
                        size: 13,
                        color: AppColors.gold.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          info.moonPhase,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.gold.withValues(alpha: 0.7),
                                fontSize: 11,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
