import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/settings/settings_cubit.dart';
import '../../logic/settings/settings_state.dart';
import '../../logic/event/event_bloc.dart';
import '../../logic/event/event_event.dart';
import '../../utils/constants.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final lang = settingsState.language;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                S.get(lang, 'settings'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              _buildAppearanceSection(context, isDark, lang),
              const SizedBox(height: 20),
              _buildNotificationSection(context, isDark, lang),
              const SizedBox(height: 20),
              _buildDataSection(context, isDark, lang),
              const SizedBox(height: 20),
              _buildAboutSection(context, isDark, lang),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppearanceSection(
    BuildContext context,
    bool isDark,
    String lang,
  ) {
    return Container(
      decoration: AppTheme.glassmorphismDecoration(context),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return Column(
            children: [
              _buildSectionHeader(
                context,
                S.get(lang, 'display'),
                Icons.palette_rounded,
              ),
              _buildSwitchTile(
                context,
                icon: state.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                title: S.get(lang, 'darkMode'),
                subtitle: state.isDarkMode
                    ? S.get(lang, 'darkModeOn')
                    : S.get(lang, 'darkModeOff'),
                value: state.isDarkMode,
                onChanged: (_) =>
                    context.read<SettingsCubit>().toggleDarkMode(),
              ),
              _buildNavTile(
                context,
                icon: Icons.language_rounded,
                title: S.get(lang, 'language'),
                trailing: lang == 'vi'
                    ? '🇻🇳 ${S.get(lang, 'vietnamese')}'
                    : '🇬🇧 ${S.get(lang, 'english')}',
                onTap: () => _showLanguagePicker(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNotificationSection(
    BuildContext context,
    bool isDark,
    String lang,
  ) {
    return Container(
      decoration: AppTheme.glassmorphismDecoration(context),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return Column(
            children: [
              _buildSectionHeader(
                context,
                S.get(lang, 'notifications'),
                Icons.notifications_rounded,
              ),
              _buildSwitchTile(
                context,
                icon: Icons.notifications_active_rounded,
                title: S.get(lang, 'notifications'),
                subtitle: state.notificationsEnabled
                    ? S.get(lang, 'notifEnabled')
                    : S.get(lang, 'notifDisabled'),
                value: state.notificationsEnabled,
                onChanged: (_) =>
                    context.read<SettingsCubit>().toggleNotifications(),
              ),
              _buildNavTile(
                context,
                icon: Icons.timer_rounded,
                title: S.get(lang, 'defaultReminder'),
                trailing: _getReminderLabel(state.defaultReminderMinutes, lang),
                onTap: () => _showReminderPicker(context, state, lang),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDataSection(BuildContext context, bool isDark, String lang) {
    return Container(
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        children: [
          _buildSectionHeader(
            context,
            lang == 'vi' ? 'Quản lý dữ liệu' : 'Data Management',
            Icons.storage_rounded,
          ),
          _buildNavTile(
            context,
            icon: Icons.file_upload_outlined,
            title: lang == 'vi' ? 'Xuất dữ liệu' : 'Export Data',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    lang == 'vi'
                        ? 'Tính năng sẽ có trong phiên bản tới'
                        : 'Coming in the next version',
                  ),
                ),
              );
            },
          ),
          _buildNavTile(
            context,
            icon: Icons.file_download_outlined,
            title: lang == 'vi' ? 'Nhập dữ liệu' : 'Import Data',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    lang == 'vi'
                        ? 'Tính năng sẽ có trong phiên bản tới'
                        : 'Coming in the next version',
                  ),
                ),
              );
            },
          ),
          _buildNavTile(
            context,
            icon: Icons.delete_forever_rounded,
            title: lang == 'vi' ? 'Xóa tất cả dữ liệu' : 'Delete All Data',
            isDestructive: true,
            onTap: () => _showClearDataDialog(context, lang),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context, bool isDark, String lang) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.gold, AppColors.goldDark],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.dark_mode_rounded,
                  color: AppColors.navyDark,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${S.get(lang, 'version')} ${AppConstants.appVersion}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            S.get(lang, 'appSlogan'),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.gold),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }

  Widget _buildNavTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? trailing,
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive
            ? AppColors.priorityHigh
            : (isDark ? AppColors.textSecondary : AppColors.lightTextSecondary),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: isDestructive ? AppColors.priorityHigh : null,
        ),
      ),
      trailing: trailing != null
          ? Text(trailing, style: Theme.of(context).textTheme.bodySmall)
          : Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.textMuted : Colors.grey,
            ),
      onTap: onTap,
    );
  }

  String _getReminderLabel(int minutes, String lang) {
    if (minutes == 0) return lang == 'vi' ? 'Không' : 'None';
    if (minutes < 60) {
      return '$minutes ${lang == 'vi' ? 'phút' : 'min'}';
    }
    if (minutes < 1440) {
      return '${minutes ~/ 60} ${lang == 'vi' ? 'giờ' : 'hr'}';
    }
    return '${minutes ~/ 1440} ${lang == 'vi' ? 'ngày' : 'day'}';
  }

  void _showLanguagePicker(BuildContext context, SettingsState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.navyMedium
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.get(state.language, 'language'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildLanguageOption(
              context,
              ctx,
              flag: '🇻🇳',
              name: 'Tiếng Việt',
              code: 'vi',
              isSelected: state.language == 'vi',
            ),
            _buildLanguageOption(
              context,
              ctx,
              flag: '🇬🇧',
              name: 'English',
              code: 'en',
              isSelected: state.language == 'en',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    BuildContext sheetContext, {
    required String flag,
    required String name,
    required String code,
    required bool isSelected,
  }) {
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 28)),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          color: isSelected ? AppColors.gold : null,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.gold)
          : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () {
        context.read<SettingsCubit>().setLanguage(code);
        Navigator.pop(sheetContext);
      },
    );
  }

  void _showReminderPicker(
    BuildContext context,
    SettingsState state,
    String lang,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.get(lang, 'defaultReminder'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...List.generate(AppConstants.reminderOptions.length, (i) {
              final minutes = AppConstants.reminderOptions[i];
              final isSelected = state.defaultReminderMinutes == minutes;
              return ListTile(
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected ? AppColors.gold : AppColors.textMuted,
                ),
                title: Text(
                  lang == 'vi'
                      ? AppConstants.reminderLabels[i]
                      : AppConstants.reminderLabelsEn[i],
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                onTap: () {
                  context.read<SettingsCubit>().setDefaultReminder(minutes);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, String lang) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_rounded, color: AppColors.priorityHigh),
            const SizedBox(width: 8),
            Text(lang == 'vi' ? 'Cảnh báo' : 'Warning'),
          ],
        ),
        content: Text(
          lang == 'vi'
              ? 'Bạn có chắc chắn muốn xóa tất cả dữ liệu?\n\nTất cả sự kiện sẽ bị xóa vĩnh viễn và không thể khôi phục.'
              : 'Are you sure you want to delete all data?\n\nAll events will be permanently deleted and cannot be restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.get(lang, 'cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<EventBloc>().add(LoadEvents());
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    lang == 'vi'
                        ? 'Đã xóa tất cả dữ liệu'
                        : 'All data has been deleted',
                  ),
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
              lang == 'vi' ? 'Xóa tất cả' : 'Delete All',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
