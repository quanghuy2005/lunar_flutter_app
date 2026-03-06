import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../logic/event/event_bloc.dart';
import '../../logic/event/event_event.dart';
import '../../models/event_model.dart';
import '../../utils/constants.dart';
import '../../utils/lunar_converter.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../widgets/dual_date_picker.dart';
import '../widgets/category_chips.dart';

class EventEditorScreen extends StatefulWidget {
  final EventModel? event;
  final DateTime? preselectedDate;

  const EventEditorScreen({super.key, this.event, this.preselectedDate});

  @override
  State<EventEditorScreen> createState() => _EventEditorScreenState();
}

class _EventEditorScreenState extends State<EventEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late DateTime _selectedDate;
  String _category = 'Công việc';
  int _priority = 1;
  int _reminderMinutes = 15;
  RecurrenceType _recurrenceType = RecurrenceType.none;
  int _recurrenceInterval = 1;
  DateTime? _recurrenceEndDate;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.event?.title ?? '');
    _descController = TextEditingController(
      text: widget.event?.description ?? '',
    );
    _selectedDate =
        widget.event?.solarDate ?? widget.preselectedDate ?? DateTime.now();
    _category = widget.event?.category ?? 'Công việc';
    _priority = widget.event?.priority ?? 1;
    _reminderMinutes = widget.event?.reminderMinutes ?? 15;
    _recurrenceType = widget.event?.recurrenceType ?? RecurrenceType.none;
    _recurrenceInterval = widget.event?.recurrenceInterval ?? 1;
    _recurrenceEndDate = widget.event?.recurrenceEndDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? S.of(context, 'editEvent') : S.of(context, 'addEvent'),
        ),
        actions: [
          TextButton(
            onPressed: _saveEvent,
            child: Text(
              S.of(context, 'save'),
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildTitleField(),
            const SizedBox(height: 24),
            DualDatePicker(
              initialDate: _selectedDate,
              onDateChanged: (date) => setState(() => _selectedDate = date),
            ),
            const SizedBox(height: 24),
            _buildCategorySection(),
            const SizedBox(height: 24),
            _buildDescriptionField(),
            const SizedBox(height: 24),
            _buildReminderSection(),
            const SizedBox(height: 24),
            _buildRecurrenceSection(),
            const SizedBox(height: 24),
            _buildPrioritySection(),
            const SizedBox(height: 32),
            _buildSaveButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: S.of(context, 'eventTitle'),
        hintText: 'Nhập tiêu đề...',
        prefixIcon: const Icon(Icons.edit_rounded, size: 20),
        suffixIcon: _titleController.text.isNotEmpty
            ? const Icon(
                Icons.check_circle,
                color: AppColors.priorityLow,
                size: 20,
              )
            : null,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Vui lòng nhập tiêu đề';
        }
        if (value.trim().length < 3) {
          return S.of(context, 'nameMin');
        }
        return null;
      },
      onChanged: (_) => setState(() {}),
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context, 'category'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        CategoryChips(
          selectedCategory: _category,
          onSelected: (cat) => setState(() => _category = cat ?? 'Khác'),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context, 'eventDesc'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _descController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: S.of(context, 'eventDesc'),
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  Widget _buildReminderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              S.of(context, 'notifications'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Switch(
              value: _reminderMinutes > 0,
              onChanged: (val) =>
                  setState(() => _reminderMinutes = val ? 15 : 0),
            ),
          ],
        ),
        if (_reminderMinutes > 0)
          AnimatedOpacity(
            opacity: _reminderMinutes > 0 ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppConstants.reminderOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final minutes = AppConstants.reminderOptions[index];
                  if (minutes == 0) return const SizedBox.shrink();
                  final isSelected = _reminderMinutes == minutes;
                  return ChoiceChip(
                    label: Text(AppConstants.reminderLabels[index]),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => _reminderMinutes = minutes),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: isSelected ? AppColors.navyDark : null,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPrioritySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context, 'priority'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(3, (index) {
            final isSelected = _priority == index;
            final color = AppColors.getPriorityColor(index);
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 2 ? 8 : 0),
                child: AnimatedScale(
                  scale: isSelected ? 1.02 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: GestureDetector(
                    onTap: () => setState(() => _priority = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? color
                              : color.withValues(alpha: 0.3),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppConstants.priorities[index],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isSelected ? color : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildRecurrenceSection() {
    final recurrenceLabels = {
      RecurrenceType.none: S.of(context, 'recurrenceNone'),
      RecurrenceType.daily: S.of(context, 'recurrenceDaily'),
      RecurrenceType.weekly: S.of(context, 'recurrenceWeekly'),
      RecurrenceType.monthly: S.of(context, 'recurrenceMonthly'),
      RecurrenceType.yearly: S.of(context, 'recurrenceYearly'),
      RecurrenceType.lunarYearly: S.of(context, 'recurrenceLunarYearly'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context, 'recurrence'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: RecurrenceType.values.map((type) {
            final isSelected = _recurrenceType == type;
            return ChoiceChip(
              label: Text(recurrenceLabels[type] ?? ''),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _recurrenceType = type;
                  if (type == RecurrenceType.none) {
                    _recurrenceEndDate = null;
                  }
                });
              },
              labelStyle: TextStyle(
                fontSize: 12,
                color: isSelected ? AppColors.navyDark : null,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            );
          }).toList(),
        ),
        if (_recurrenceType != RecurrenceType.none) ...[
          const SizedBox(height: 14),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate:
                    _recurrenceEndDate ??
                    DateTime.now().add(const Duration(days: 365)),
                firstDate: _selectedDate,
                lastDate: DateTime(2100),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: Theme.of(
                        context,
                      ).colorScheme.copyWith(primary: AppColors.gold),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                setState(() => _recurrenceEndDate = picked);
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.navyDark.withValues(alpha: 0.5)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: _recurrenceEndDate != null
                    ? Border.all(color: AppColors.gold.withValues(alpha: 0.5))
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.event_rounded,
                    size: 18,
                    color: _recurrenceEndDate != null
                        ? AppColors.gold
                        : AppColors.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _recurrenceEndDate != null
                        ? '${S.of(context, 'endsOn')}: ${DateFormat('dd/MM/yyyy').format(_recurrenceEndDate!)}'
                        : S.of(context, 'noEndDate'),
                    style: TextStyle(
                      color: _recurrenceEndDate != null
                          ? AppColors.gold
                          : AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  if (_recurrenceEndDate != null)
                    GestureDetector(
                      onTap: () {
                        setState(() => _recurrenceEndDate = null);
                      },
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _saveEvent,
        icon: Icon(
          _isEditing ? Icons.save_rounded : Icons.add_circle_outline_rounded,
        ),
        label: Text(
          _isEditing ? S.of(context, 'editEvent') : S.of(context, 'save'),
        ),
      ),
    );
  }

  void _saveEvent() {
    if (!_formKey.currentState!.validate()) return;

    final lunar = LunarConverter.solarToLunar(_selectedDate);
    final now = DateTime.now();

    final event = EventModel(
      id: widget.event?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      solarDate: _selectedDate,
      lunarDate: lunar.fullFormatted,
      category: _category,
      priority: _priority,
      reminderMinutes: _reminderMinutes,
      recurrenceType: _recurrenceType,
      recurrenceInterval: _recurrenceInterval,
      recurrenceEndDate: _recurrenceEndDate,
      createdAt: widget.event?.createdAt ?? now,
      updatedAt: now,
    );

    if (_isEditing) {
      context.read<EventBloc>().add(UpdateEvent(event));
    } else {
      context.read<EventBloc>().add(AddEvent(event));
    }

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? S.of(context, 'eventUpdated')
              : S.of(context, 'eventCreated'),
        ),
        backgroundColor: AppColors.gold.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
