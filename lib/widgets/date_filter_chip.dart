import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One day as the app shows it, e.g. "12 Dec 2025".
String formatDayLabel(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// A calendar chip in the same style as the period chips:
/// a calendar icon plus a date (or "Pick a date" when nothing
/// is picked yet). Tapping it opens the calendar — any day
/// from 1 Jan 2024 up to today — and the picked day comes back
/// through [onDatePicked]. When a date is picked and [onClear]
/// is given, a small x appears to drop the date again.
class DateFilterChip extends StatelessWidget {
  final DateTime? selectedDate;
  final bool selected;
  final ValueChanged<DateTime> onDatePicked;
  final VoidCallback? onClear;

  const DateFilterChip({
    super.key,
    required this.selectedDate,
    required this.selected,
    required this.onDatePicked,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final picked = selectedDate;
    return InputChip(
      avatar: Icon(
        Icons.calendar_today,
        size: 16,
        color: selected ? AppTheme.primary : AppTheme.muted,
      ),
      label: Text(picked == null ? 'Pick a date' : formatDayLabel(picked)),
      selected: selected,
      onPressed: () async {
        final now = DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: picked ?? now,
          firstDate: DateTime(2024, 1, 1),
          lastDate: now,
        );
        if (date != null) onDatePicked(date);
      },
      onDeleted: picked == null ? null : onClear,
      deleteIcon: const Icon(Icons.clear, size: 16),
      deleteIconColor: AppTheme.muted,
      deleteButtonTooltipMessage: 'Clear date',
      selectedColor: AppTheme.pastel(AppTheme.primary),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primary : AppTheme.muted,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected ? AppTheme.primary : AppTheme.border,
      ),
      showCheckmark: false,
    );
  }
}
