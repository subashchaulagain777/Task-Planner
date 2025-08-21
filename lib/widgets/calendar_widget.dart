import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/calendar_day.dart';
import '../models/calendar_month.dart';
import '../models/task.dart';
import '../providers/calendar_providers.dart';
import '../providers/task_providers.dart';
import 'calendar_day_cell.dart';
import 'calendar_header.dart';

class CalendarWidget extends ConsumerWidget {
  const CalendarWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMonth = ref.watch(currentMonthWithTasksProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final calendarNotifier = ref.read(currentMonthProvider.notifier);

    return Column(
      children: [
        // Calendar header with navigation
        CalendarHeader(
          month: currentMonth,
          onPreviousMonth: () => calendarNotifier.goToPreviousMonth(),
          onNextMonth: () => calendarNotifier.goToNextMonth(),
          onCurrentMonth: () => calendarNotifier.goToCurrentMonth(),
        ),

        const SizedBox(height: 16),

        // Week day headers
        _buildWeekDayHeaders(),

        const SizedBox(height: 8),

        // Calendar grid
        Expanded(
          child: _buildCalendarGrid(
            context,
            ref,
            currentMonth,
            selectedDate,
            calendarNotifier,
          ),
        ),
      ],
    );
  }

  Widget _buildWeekDayHeaders() {
    return Row(
      children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((day) {
        return Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              day,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid(
    BuildContext context,
    WidgetRef ref,
    CalendarMonth month,
    DateTime selectedDate,
    CalendarMonthNotifier calendarNotifier,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.2,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: month.days.length,
      itemBuilder: (context, index) {
        final day = month.days[index];
        final isSelected = _isSameDay(day.date, selectedDate);

        return CalendarDayCell(
          day: day,
          isSelected: isSelected,
          onTap: () {
            ref.read(selectedDateProvider.notifier).state = day.date;
            calendarNotifier.goToMonth(day.date);
          },
          onTaskTap: (task) {
            // Handle task tap - could open task details or edit dialog
            _showTaskDetails(context, ref, task);
          },
        );
      },
    );
  }

  void _showTaskDetails(BuildContext context, WidgetRef ref, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description != null && task.description!.isNotEmpty) ...[
              Text('Description:'),
              Text(task.description!),
              const SizedBox(height: 16),
            ],
            Text('Priority: ${task.priorityText}'),
            Text('Status: ${task.status.name}'),
            if (task.dueDate != null) ...[
              Text('Due: ${_formatDateTime(task.dueDate!)}'),
            ],
            if (task.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Tags: ${task.tags.join(', ')}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(tasksProvider.notifier).toggleTaskStatus(task.id);
              Navigator.of(context).pop();
            },
            child: Text(
              task.status == TaskStatus.completed
                  ? 'Mark Incomplete'
                  : 'Mark Complete',
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
