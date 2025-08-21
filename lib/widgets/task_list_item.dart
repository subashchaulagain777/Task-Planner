import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onStatusChanged;
  final VoidCallback? onTap;

  const TaskListItem({
    super.key,
    required this.task,
    this.onStatusChanged,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getPriorityColor().withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: onStatusChanged,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: task.status == TaskStatus.completed
                        ? _getPriorityColor()
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: task.status == TaskStatus.completed
                          ? _getPriorityColor()
                          : Colors.grey.shade400,
                      width: 1.5,
                    ),
                  ),
                  child: task.status == TaskStatus.completed
                      ? const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 12,
                        )
                      : null,
                ),
              ),

              const SizedBox(width: 12),

              // Task content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: task.status == TaskStatus.completed
                            ? Colors.grey.shade500
                            : Colors.grey.shade800,
                        decoration: task.status == TaskStatus.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Tags and due date
                    if (task.tags.isNotEmpty || task.dueDate != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Tags (show only first 2)
                          if (task.tags.isNotEmpty) ...[
                            ...task.tags.take(2).map((tag) {
                              return Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }),
                            if (task.tags.length > 2)
                              Text(
                                '+${task.tags.length - 2}',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                          ],

                          // Due date
                          if (task.dueDate != null) ...[
                            if (task.tags.isNotEmpty) const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 12,
                                  color: _getDueDateColor(),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  _formatDueDate(task.dueDate!),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: _getDueDateColor(),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Priority and status indicators
              Column(
                children: [
                  // Priority indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _getPriorityColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      task.priorityText,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: _getPriorityColor(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Status indicators
                  if (task.isOverdue)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'OVERDUE',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ),

                  // Show description indicator if task has description
                  if (task.description != null && task.description!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        Icons.description,
                        size: 12,
                        color: Colors.blue.shade600,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor() {
    switch (task.priority) {
      case TaskPriority.low:
        return const Color(0xFF10B981); // Green
      case TaskPriority.medium:
        return const Color(0xFFF59E0B); // Amber
      case TaskPriority.high:
        return const Color(0xFFEF4444); // Red
      case TaskPriority.urgent:
        return const Color(0xFF8B5CF6); // Purple
    }
  }

  Color _getDueDateColor() {
    if (task.isOverdue) {
      return Colors.red;
    } else if (task.isDueToday) {
      return const Color(0xFF10B981); // Green
    } else if (task.isDueSoon) {
      return const Color(0xFFF59E0B); // Amber
    } else {
      return Colors.grey.shade500;
    }
  }

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (dueDay == today) {
      return 'Today';
    } else if (dueDay == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (dueDay.isBefore(today)) {
      final daysDiff = today.difference(dueDay).inDays;
      return '$daysDiff day${daysDiff == 1 ? '' : 's'} ago';
    } else {
      final daysDiff = dueDay.difference(today).inDays;
      if (daysDiff <= 7) {
        return 'In $daysDiff day${daysDiff == 1 ? '' : 's'}';
      } else {
        return '${dueDate.day}/${dueDate.month}';
      }
    }
  }
}
