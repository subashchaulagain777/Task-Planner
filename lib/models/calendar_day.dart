import 'package:flutter/material.dart';
import 'task.dart';

class CalendarDay {
  final DateTime date;
  final List<Task> tasks;
  final List<Task> completedTasks;
  final List<Task> pendingTasks;
  final bool isToday;
  final bool isSelected;
  final bool isCurrentMonth;

  CalendarDay({
    required this.date,
    required this.tasks,
    List<Task>? completedTasks,
    List<Task>? pendingTasks,
    this.isToday = false,
    this.isSelected = false,
    this.isCurrentMonth = true,
  })  : completedTasks = completedTasks ??
            tasks.where((t) => t.status == TaskStatus.completed).toList(),
        pendingTasks = pendingTasks ??
            tasks.where((t) => t.status != TaskStatus.completed).toList();

  factory CalendarDay.fromTasks(DateTime date, List<Task> tasks) {
    final isToday = _isToday(date);
    return CalendarDay(
      date: date,
      tasks: tasks,
      isToday: isToday,
    );
  }

  static bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  CalendarDay copyWith({
    DateTime? date,
    List<Task>? tasks,
    List<Task>? completedTasks,
    List<Task>? pendingTasks,
    bool? isToday,
    bool? isSelected,
    bool? isCurrentMonth,
  }) {
    return CalendarDay(
      date: date ?? this.date,
      tasks: tasks ?? this.tasks,
      completedTasks: completedTasks ?? this.completedTasks,
      pendingTasks: pendingTasks ?? this.pendingTasks,
      isToday: isToday ?? this.isToday,
      isSelected: isSelected ?? this.isSelected,
      isCurrentMonth: isCurrentMonth ?? this.isCurrentMonth,
    );
  }

  List<Task> get morningTasks => tasks
      .where((task) => task.dueDate != null && task.dueDate!.hour < 12)
      .toList();

  List<Task> get afternoonTasks => tasks
      .where(
        (task) =>
            task.dueDate != null &&
            task.dueDate!.hour >= 12 &&
            task.dueDate!.hour < 17,
      )
      .toList();

  List<Task> get eveningTasks => tasks
      .where((task) => task.dueDate != null && task.dueDate!.hour >= 17)
      .toList();

  List<Task> get allDayTasks =>
      tasks.where((task) => task.dueDate == null).toList();

  double get completionPercentage {
    if (tasks.isEmpty) return 0.0;
    return completedTasks.length / tasks.length;
  }

  Map<TaskPriority, int> get priorityDistribution {
    final distribution = <TaskPriority, int>{};
    for (final priority in TaskPriority.values) {
      distribution[priority] =
          tasks.where((task) => task.priority == priority).length;
    }
    return distribution;
  }

  List<Task> get overdueTasks => tasks.where((task) => task.isOverdue).toList();

  List<Task> get urgentTasks => tasks
      .where(
        (task) =>
            task.priority == TaskPriority.urgent ||
            task.priority == TaskPriority.high,
      )
      .toList();

  bool get hasTasks => tasks.isNotEmpty;

  bool get hasCompletedTasks => completedTasks.isNotEmpty;

  bool get hasPendingTasks => pendingTasks.isNotEmpty;

  String get dayName {
    switch (date.weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }

  String get monthName {
    switch (date.month) {
      case 1:
        return 'Jan';
      case 2:
        return 'Feb';
      case 3:
        return 'Mar';
      case 4:
        return 'Apr';
      case 5:
        return 'May';
      case 6:
        return 'Jun';
      case 7:
        return 'Jul';
      case 8:
        return 'Aug';
      case 9:
        return 'Sep';
      case 10:
        return 'Oct';
      case 11:
        return 'Nov';
      case 12:
        return 'Dec';
      default:
        return '';
    }
  }

  String get formattedDate => '${date.day}';
  String get formattedMonth => monthName;
  String get formattedYear => '${date.year}';

  int get weekNumber {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysSinceFirstDay = date.difference(firstDayOfYear).inDays;
    return ((daysSinceFirstDay + firstDayOfYear.weekday - 1) / 7).ceil();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalendarDay &&
        other.date.year == date.year &&
        other.date.month == date.month &&
        other.date.day == date.day;
  }

  @override
  int get hashCode => date.hashCode;

  @override
  String toString() {
    return 'CalendarDay(date: $date, tasks: ${tasks.length}, completed: ${completedTasks.length})';
  }
}
