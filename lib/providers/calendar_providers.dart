import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/calendar_day.dart';
import '../models/calendar_month.dart';
import '../models/task.dart';
import '../services/task_service.dart';

// Provider for the TaskService instance
final taskServiceProvider = Provider<TaskService>((ref) {
  return TaskService();
});

// Provider for current month
final currentMonthProvider =
    StateNotifierProvider<CalendarMonthNotifier, CalendarMonth>((ref) {
  return CalendarMonthNotifier();
});

// Provider for selected date
final selectedDateProvider =
    StateNotifierProvider<SelectedDateNotifier, DateTime>((ref) {
  return SelectedDateNotifier();
});

// Provider for calendar view mode
final calendarViewModeProvider =
    StateNotifierProvider<CalendarViewModeNotifier, CalendarViewMode>((ref) {
  return CalendarViewModeNotifier();
});

// Provider for tasks for a specific date
final tasksForDateProvider = Provider.family<List<Task>, DateTime>((ref, date) {
  final taskService = ref.watch(taskServiceProvider);
  return taskService.getTasksForDate(date);
});

// Provider for current month with tasks
final currentMonthWithTasksProvider = Provider<CalendarMonth>((ref) {
  final month = ref.watch(currentMonthProvider);
  final taskService = ref.watch(taskServiceProvider);

  // Update the month with task data
  final updatedDays = month.days.map((day) {
    final tasks = taskService.getTasksForDate(day.date);
    return day.copyWith(tasks: tasks);
  }).toList();

  return month.copyWith(days: updatedDays);
});

// Provider for week view
final weekViewProvider =
    Provider.family<List<CalendarDay>, DateTime>((ref, startDate) {
  final taskService = ref.watch(taskServiceProvider);
  final endDate = startDate.add(const Duration(days: 6));

  final days = <CalendarDay>[];
  for (int i = 0; i < 7; i++) {
    final date = startDate.add(Duration(days: i));
    final dayTasks = taskService.getTasksForDate(date);
    days.add(CalendarDay.fromTasks(date, dayTasks));
  }

  return days;
});

// Provider for day view
final dayViewProvider = Provider.family<CalendarDay, DateTime>((ref, date) {
  final taskService = ref.watch(taskServiceProvider);
  final tasks = taskService.getTasksForDate(date);
  return CalendarDay.fromTasks(date, tasks);
});

// Provider for month statistics
final monthStatsProvider = Provider<Map<String, int>>((ref) {
  final month = ref.watch(currentMonthProvider);
  final taskService = ref.watch(taskServiceProvider);

  int totalTasks = 0;
  int completedTasks = 0;
  int overdueTasks = 0;

  for (final day in month.days) {
    final tasks = taskService.getTasksForDate(day.date);
    totalTasks += tasks.length;
    completedTasks +=
        tasks.where((t) => t.status == TaskStatus.completed).length;
    overdueTasks += tasks.where((t) => t.isOverdue).length;
  }

  return {
    'total': totalTasks,
    'completed': completedTasks,
    'overdue': overdueTasks,
  };
});

// Provider for weekly statistics
final weeklyStatsProvider =
    Provider.family<Map<String, int>, DateTime>((ref, startDate) {
  final weekDays = ref.watch(weekViewProvider(startDate));

  int totalTasks = 0;
  int completedTasks = 0;
  int overdueTasks = 0;

  for (final day in weekDays) {
    totalTasks += day.tasks.length;
    completedTasks += day.completedTasks.length;
    overdueTasks += day.overdueTasks.length;
  }

  return {
    'total': totalTasks,
    'completed': completedTasks,
    'overdue': overdueTasks,
  };
});

// Provider for daily statistics
final dailyStatsProvider =
    Provider.family<Map<String, int>, DateTime>((ref, date) {
  final day = ref.watch(dayViewProvider(date));

  return {
    'total': day.tasks.length,
    'completed': day.completedTasks.length,
    'overdue': day.overdueTasks.length,
    'highPriority': day.tasks
        .where((t) =>
            t.priority == TaskPriority.high ||
            t.priority == TaskPriority.urgent)
        .length,
    'dueToday': day.tasks.where((t) => t.isDueToday).length,
  };
});

// Notifiers
class CalendarMonthNotifier extends StateNotifier<CalendarMonth> {
  CalendarMonthNotifier() : super(CalendarMonth.current());

  void goToNextMonth() {
    state = state.nextMonth();
  }

  void goToPreviousMonth() {
    state = state.previousMonth();
  }

  void goToMonth(DateTime date) {
    state = CalendarMonth.fromDate(date);
  }

  void goToCurrentMonth() {
    state = CalendarMonth.current();
  }
}

class SelectedDateNotifier extends StateNotifier<DateTime> {
  SelectedDateNotifier() : super(DateTime.now());

  void selectDate(DateTime date) {
    state = date;
  }

  void selectToday() {
    state = DateTime.now();
  }
}

class CalendarViewModeNotifier extends StateNotifier<CalendarViewMode> {
  CalendarViewModeNotifier() : super(CalendarViewMode.month);

  void setViewMode(CalendarViewMode mode) {
    state = mode;
  }

  void toggleViewMode() {
    switch (state) {
      case CalendarViewMode.month:
        state = CalendarViewMode.week;
        break;
      case CalendarViewMode.week:
        state = CalendarViewMode.day;
        break;
      case CalendarViewMode.day:
        state = CalendarViewMode.month;
        break;
    }
  }
}

// Calendar view modes
enum CalendarViewMode { month, week, day }

// Helper function to check if two dates are the same day
bool _isSameDay(DateTime date1, DateTime date2) {
  return date1.year == date2.year &&
      date1.month == date2.month &&
      date1.day == date2.day;
}
