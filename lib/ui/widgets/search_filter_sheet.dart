import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../logic/event/event_bloc.dart';
import '../../logic/event/event_state.dart';
import '../../models/event_model.dart';
import '../../l10n/app_strings.dart';
import '../../utils/constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../screens/event_detail_screen.dart';

class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({super.key});

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  int? _selectedPriority;
  DateTimeRange? _dateRange;
  List<EventModel> _filteredEvents = [];
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final state = context.read<EventBloc>().state;
    if (state is! EventLoaded) return;

    final query = _searchController.text.trim().toLowerCase();
    var results = List<EventModel>.from(state.allEvents);

    if (query.isNotEmpty) {
      results = results.where((e) {
        return e.title.toLowerCase().contains(query) ||
            e.description.toLowerCase().contains(query) ||
            e.category.toLowerCase().contains(query);
      }).toList();
    }

    if (_selectedCategory != null) {
      results = results.where((e) => e.category == _selectedCategory).toList();
    }

    if (_selectedPriority != null) {
      results = results.where((e) => e.priority == _selectedPriority).toList();
    }

    if (_dateRange != null) {
      results = results.where((e) {
        return !e.solarDate.isBefore(_dateRange!.start) &&
            !e.solarDate.isAfter(_dateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    results.sort((a, b) => b.solarDate.compareTo(a.solarDate));

    setState(() {
      _filteredEvents = results;
      _hasSearched = true;
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategory = null;
      _selectedPriority = null;
      _dateRange = null;
      _filteredEvents = [];
      _hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.navyMedium : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.gold,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      S.of(context, 'searchFilter'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (_hasSearched)
                      TextButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.clear_all_rounded, size: 18),
                        label: Text(S.of(context, 'clearAll')),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.priorityHigh,
                        ),
                      ),
                  ],
                ),
              ),
              // Search field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => _applyFilters(),
                  decoration: InputDecoration(
                    hintText: S.of(context, 'searchEvents'),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilters();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark
                        ? AppColors.navyDark.withValues(alpha: 0.5)
                        : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: AppColors.gold.withValues(alpha: 0.5),
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Filter chips
              _buildFilterSection(context, isDark),
              const SizedBox(height: 8),
              // Results
              Expanded(child: _buildResults(context, scrollController)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterSection(BuildContext context, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category filter
          Text(
            S.of(context, 'category'),
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: AppConstants.categories.map((cat) {
              final isSelected = _selectedCategory == cat;
              return FilterChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = selected ? cat : null;
                  });
                  _applyFilters();
                },
                selectedColor: AppColors.gold.withValues(alpha: 0.2),
                checkmarkColor: AppColors.gold,
                backgroundColor: isDark
                    ? AppColors.navyDark.withValues(alpha: 0.5)
                    : Colors.grey.shade100,
                side: BorderSide(
                  color: isSelected ? AppColors.gold : Colors.transparent,
                ),
                labelStyle: TextStyle(
                  color: isSelected
                      ? AppColors.gold
                      : (isDark
                            ? AppColors.textPrimary
                            : AppColors.lightTextPrimary),
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          // Priority filter
          Text(
            S.of(context, 'priority'),
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildPriorityChip(
                context,
                3,
                S.of(context, 'high'),
                AppColors.priorityHigh,
                isDark,
              ),
              const SizedBox(width: 8),
              _buildPriorityChip(
                context,
                2,
                S.of(context, 'medium'),
                AppColors.gold,
                isDark,
              ),
              const SizedBox(width: 8),
              _buildPriorityChip(
                context,
                1,
                S.of(context, 'low'),
                AppColors.priorityLow,
                isDark,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Date range
          InkWell(
            onTap: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDateRange: _dateRange,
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
              if (range != null) {
                setState(() => _dateRange = range);
                _applyFilters();
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.navyDark.withValues(alpha: 0.5)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: _dateRange != null
                    ? Border.all(color: AppColors.gold.withValues(alpha: 0.5))
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.date_range_rounded,
                    size: 18,
                    color: _dateRange != null
                        ? AppColors.gold
                        : AppColors.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _dateRange != null
                        ? '${DateFormat('dd/MM').format(_dateRange!.start)} - ${DateFormat('dd/MM').format(_dateRange!.end)}'
                        : S.of(context, 'dateRange'),
                    style: TextStyle(
                      color: _dateRange != null
                          ? AppColors.gold
                          : AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  if (_dateRange != null)
                    GestureDetector(
                      onTap: () {
                        setState(() => _dateRange = null);
                        _applyFilters();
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
      ),
    );
  }

  Widget _buildPriorityChip(
    BuildContext context,
    int priority,
    String label,
    Color color,
    bool isDark,
  ) {
    final isSelected = _selectedPriority == priority;
    return Expanded(
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedPriority = selected ? priority : null;
          });
          _applyFilters();
        },
        selectedColor: color.withValues(alpha: 0.2),
        checkmarkColor: color,
        backgroundColor: isDark
            ? AppColors.navyDark.withValues(alpha: 0.5)
            : Colors.grey.shade100,
        side: BorderSide(color: isSelected ? color : Colors.transparent),
        labelStyle: TextStyle(
          color: isSelected
              ? color
              : (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary),
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    ScrollController scrollController,
  ) {
    if (!_hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.manage_search_rounded,
              size: 48,
              color: AppColors.textMuted.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            Text(
              S.of(context, 'startSearching'),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    if (_filteredEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textMuted.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            Text(
              S.of(context, 'noSearchResults'),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: _filteredEvents.length,
      itemBuilder: (context, index) {
        final event = _filteredEvents[index];
        return _buildEventResultCard(context, event);
      },
    );
  }

  Widget _buildEventResultCard(BuildContext context, EventModel event) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final priorityColor = event.priority == 3
        ? AppColors.priorityHigh
        : event.priority == 2
        ? AppColors.gold
        : AppColors.priorityLow;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.navyDark.withValues(alpha: 0.5)
                : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? AppColors.textMuted.withValues(alpha: 0.1)
                  : Colors.grey.shade200,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateFormat('dd/MM/yyyy').format(event.solarDate)} • ${event.category}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
