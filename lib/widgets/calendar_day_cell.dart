import 'package:flutter/material.dart';
import '../models/calendar_day.dart';
import '../models/task.dart';

class CalendarDayCell extends StatelessWidget {
  final CalendarDay day;
  final bool isSelected;
  final VoidCallback onTap;
  final Function(Task task) onTaskTap;

  const CalendarDayCell({
    super.key,
    required this.day,
    required this.isSelected,
    required this.onTap,
    required this.onTaskTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: _getBackgroundColor(),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _getBorderColor(),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              // Date number
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    day.formattedDate,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _getTextColor(),
                    ),
                  ),
                  if (day.isToday)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 4),

              // Task indicators
              if (day.hasTasks) ...[
                Expanded(
                  child: Column(
                    children: [
                      // Completed tasks indicator
                      if (day.hasCompletedTasks)
                        Container(
                          width: double.infinity,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),

                      const SizedBox(height: 2),

                      // Pending tasks indicator
                      if (day.hasPendingTasks)
                        Container(
                          width: double.infinity,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),

                      const SizedBox(height: 2),

                      // Overdue tasks indicator
                      if (day.overdueTasks.isNotEmpty)
                        Container(
                          width: double.infinity,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),

                      const SizedBox(height: 2),

                      // Urgent tasks indicator
                      if (day.urgentTasks.isNotEmpty)
                        Container(
                          width: double.infinity,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.purple,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // Task count
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getTaskCountBackgroundColor(),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${day.tasks.length}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getTaskCountTextColor(),
                    ),
                  ),
                ),
              ] else ...[
                // Empty day indicator
                Expanded(
                  child: Container(
                    width: double.infinity,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    if (isSelected) {
      return Colors.blue[50]!;
    }
    if (day.isToday) {
      return Colors.blue[100]!;
    }
    if (!day.isCurrentMonth) {
      return Colors.grey[50]!;
    }
    return Colors.white;
  }

  Color _getBorderColor() {
    if (isSelected) {
      return Colors.blue;
    }
    if (day.isToday) {
      return Colors.blue;
    }
    if (!day.isCurrentMonth) {
      return Colors.grey[300]!;
    }
    return Colors.grey[300]!;
  }

  Color _getTextColor() {
    if (!day.isCurrentMonth) {
      return Colors.grey[400]!;
    }
    if (day.isToday) {
      return Colors.blue[700]!;
    }
    return Colors.black87;
  }

  Color _getTaskCountBackgroundColor() {
    if (day.overdueTasks.isNotEmpty) {
      return Colors.red[100]!;
    }
    if (day.urgentTasks.isNotEmpty) {
      return Colors.purple[100]!;
    }
    if (day.hasPendingTasks) {
      return Colors.orange[100]!;
    }
    if (day.hasCompletedTasks) {
      return Colors.green[100]!;
    }
    return Colors.grey[200]!;
  }

  Color _getTaskCountTextColor() {
    if (day.overdueTasks.isNotEmpty) {
      return Colors.red[700]!;
    }
    if (day.urgentTasks.isNotEmpty) {
      return Colors.purple[700]!;
    }
    if (day.hasPendingTasks) {
      return Colors.orange[700]!;
    }
    if (day.hasCompletedTasks) {
      return Colors.green[700]!;
    }
    return Colors.grey[600]!;
  }
}
