import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FilterTabsWidget extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onFilterChanged;
  final List<String> subjects;

  const FilterTabsWidget({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.subjects,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> filterOptions = [
      {'key': 'all', 'label': 'All', 'icon': 'apps'},
      {'key': 'recent', 'label': 'Recent', 'icon': 'schedule'},
      {'key': 'bookmarked', 'label': 'Bookmarked', 'icon': 'bookmark'},
      {'key': 'pinned', 'label': 'Pinned', 'icon': 'push_pin'},
    ];

    return Container(
      height: 6.h,
      margin: EdgeInsets.symmetric(vertical: 1.h),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: filterOptions.length + subjects.length,
        itemBuilder: (context, index) {
          if (index < filterOptions.length) {
            final filter = filterOptions[index];
            final isSelected = selectedFilter == filter['key'];

            return _buildFilterChip(
              label: filter['label']!,
              icon: filter['icon']!,
              isSelected: isSelected,
              onTap: () => onFilterChanged(filter['key']!),
            );
          } else {
            final subjectIndex = index - filterOptions.length;
            final subject = subjects[subjectIndex];
            final isSelected = selectedFilter == subject.toLowerCase();

            return _buildFilterChip(
              label: subject,
              icon: _getSubjectIcon(subject),
              isSelected: isSelected,
              onTap: () => onFilterChanged(subject.toLowerCase()),
            );
          }
        },
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 2.w),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.borderSubtleLight,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: isSelected
                  ? AppTheme.lightTheme.colorScheme.onPrimary
                  : AppTheme.textSecondaryLight,
              size: 4.w,
            ),
            SizedBox(width: 2.w),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.onPrimary
                    : AppTheme.textSecondaryLight,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSubjectIcon(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
      case 'math':
        return 'calculate';
      case 'science':
        return 'science';
      case 'physics':
        return 'physics';
      case 'chemistry':
        return 'biotech';
      case 'biology':
        return 'eco';
      case 'history':
        return 'history_edu';
      case 'english':
      case 'literature':
        return 'menu_book';
      case 'computer science':
      case 'programming':
        return 'computer';
      case 'geography':
        return 'public';
      case 'art':
        return 'palette';
      case 'music':
        return 'music_note';
      default:
        return 'school';
    }
  }
}
