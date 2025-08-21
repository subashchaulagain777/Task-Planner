import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/calendar_day.dart';
import '../models/task.dart';
import '../providers/calendar_providers.dart';
import '../providers/task_providers.dart';
import 'task_card.dart';

class DayViewWidget extends ConsumerWidget {
  final DateTime date;

  const DayViewWidget({super.key, required this.date});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(dayViewProvider(date));
    final stats = ref.watch(dailyStatsProvider(date));

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day header
          _buildDayHeader(context, day),

          const SizedBox(height: 16),

          // Day statistics
          _buildDayStatistics(stats),

          const SizedBox(height: 16),

          // Tasks by time slots
          Expanded(child: _buildTasksByTimeSlots(context, ref, day)),
        ],
      ),
    );
  }

  Widget _buildDayHeader(BuildContext context, CalendarDay day) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            color: Theme.of(context).colorScheme.primary,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.dayName,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${day.formattedDate} ${day.monthName} ${day.formattedYear}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (day.isToday)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Today',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayStatistics(Map<String, int> stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Day Overview',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem('Total', stats['total'] ?? 0, Icons.list),
              _buildStatItem(
                'Completed',
                stats['completed'] ?? 0,
                Icons.check_circle,
                Colors.green,
              ),
              _buildStatItem(
                'Overdue',
                stats['overdue'] ?? 0,
                Icons.warning,
                Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                'High Priority',
                stats['highPriority'] ?? 0,
                Icons.priority_high,
                Colors.orange,
              ),
              _buildStatItem(
                'Due Today',
                stats['dueToday'] ?? 0,
                Icons.today,
                Colors.blue,
              ),
              _buildStatItem(
                'Pending',
                (stats['total'] ?? 0) - (stats['completed'] ?? 0),
                Icons.pending,
                Colors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    int value,
    IconData icon, [
    Color? color,
  ]) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color ?? Colors.grey[600], size: 24),
          const SizedBox(height: 4),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.grey[800],
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTasksByTimeSlots(
    BuildContext context,
    WidgetRef ref,
    CalendarDay day,
  ) {
    return ListView(
      children: [
        // All-day tasks
        if (day.allDayTasks.isNotEmpty) ...[
          _buildTimeSlotSection(
            context,
            'All Day',
            Icons.schedule,
            day.allDayTasks,
            ref,
          ),
          const SizedBox(height: 16),
        ],

        // Morning tasks
        if (day.morningTasks.isNotEmpty) ...[
          _buildTimeSlotSection(
            context,
            'Morning (Before 12 PM)',
            Icons.wb_sunny,
            day.morningTasks,
            ref,
          ),
          const SizedBox(height: 16),
        ],

        // Afternoon tasks
        if (day.afternoonTasks.isNotEmpty) ...[
          _buildTimeSlotSection(
            context,
            'Afternoon (12 PM - 5 PM)',
            Icons.wb_sunny_outlined,
            day.afternoonTasks,
            ref,
          ),
          const SizedBox(height: 16),
        ],

        // Evening tasks
        if (day.eveningTasks.isNotEmpty) ...[
          _buildTimeSlotSection(
            context,
            'Evening (After 5 PM)',
            Icons.nightlight,
            day.eveningTasks,
            ref,
          ),
          const SizedBox(height: 16),
        ],

        // No tasks message
        if (day.tasks.isEmpty) ...[
          Center(
            child: Column(
              children: [
                Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No tasks scheduled for this day',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add a new task',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTimeSlotSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Task> tasks,
    WidgetRef ref,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '${tasks.length} task${tasks.length == 1 ? '' : 's'}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...tasks.map(
          (task) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TaskCard(
              task: task,
              onStatusChanged: () {
                ref.read(tasksProvider.notifier).toggleTaskStatus(task.id);
              },
            ),
          ),
        ),
      ],
    );
  }
}
