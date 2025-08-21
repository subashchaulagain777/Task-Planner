import 'calendar_day.dart';

class CalendarMonth {
  final int year;
  final int month;
  final List<CalendarDay> days;

  const CalendarMonth({
    required this.year,
    required this.month,
    required this.days,
  });

  factory CalendarMonth.current() {
    final now = DateTime.now();
    return CalendarMonth.fromDate(now);
  }

  factory CalendarMonth.next(CalendarMonth current) {
    DateTime nextDate;
    if (current.month == 12) {
      nextDate = DateTime(current.year + 1, 1, 1);
    } else {
      nextDate = DateTime(current.year, current.month + 1, 1);
    }
    return CalendarMonth.fromDate(nextDate);
  }

  factory CalendarMonth.previous(CalendarMonth current) {
    DateTime prevDate;
    if (current.month == 1) {
      prevDate = DateTime(current.year - 1, 12, 1);
    } else {
      prevDate = DateTime(current.year, current.month - 1, 1);
    }
    return CalendarMonth.fromDate(prevDate);
  }

  factory CalendarMonth.fromDate(DateTime date) {
    final year = date.year;
    final month = date.month;

    final firstDay = DateTime(year, month, 1);

    final lastDay = DateTime(year, month + 1, 0);

    final startOfWeek = firstDay.subtract(Duration(days: firstDay.weekday - 1));

    final endOfWeek = lastDay.add(Duration(days: 7 - lastDay.weekday));

    final days = <CalendarDay>[];

    DateTime currentDate = startOfWeek;
    while (currentDate.isBefore(endOfWeek.add(const Duration(days: 1)))) {
      final isCurrentMonth = currentDate.month == month;
      final isToday = _isToday(currentDate);

      days.add(CalendarDay.fromTasks(
        currentDate,
        [],
      ));

      currentDate = currentDate.add(const Duration(days: 1));
    }

    return CalendarMonth(
      year: year,
      month: month,
      days: days,
    );
  }

  CalendarMonth copyWith({
    int? year,
    int? month,
    List<CalendarDay>? days,
  }) {
    return CalendarMonth(
      year: year ?? this.year,
      month: month ?? this.month,
      days: days ?? this.days,
    );
  }

  CalendarMonth nextMonth() {
    DateTime nextDate;
    if (month == 12) {
      nextDate = DateTime(year + 1, 1, 1);
    } else {
      nextDate = DateTime(year, month + 1, 1);
    }
    return CalendarMonth.fromDate(nextDate);
  }

  CalendarMonth previousMonth() {
    DateTime prevDate;
    if (month == 1) {
      prevDate = DateTime(year - 1, 12, 1);
    } else {
      prevDate = DateTime(year, month - 1, 1);
    }
    return CalendarMonth.fromDate(prevDate);
  }

  static bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  int get totalDays => days.length;
  int get totalTasks => days.fold(0, (sum, day) => sum + day.tasks.length);
  int get totalCompletedTasks =>
      days.fold(0, (sum, day) => sum + day.completedTasks.length);
  int get totalPendingTasks =>
      days.fold(0, (sum, day) => sum + day.pendingTasks.length);
  double get completionPercentage =>
      totalTasks > 0 ? totalCompletedTasks / totalTasks : 0.0;

  List<CalendarDay> get daysWithTasks =>
      days.where((day) => day.hasTasks).toList();
  List<CalendarDay> get daysWithCompletedTasks =>
      days.where((day) => day.hasCompletedTasks).toList();
  List<CalendarDay> get daysWithPendingTasks =>
      days.where((day) => day.hasPendingTasks).toList();

  String get monthName {
    switch (month) {
      case 1:
        return 'January';
      case 2:
        return 'February';
      case 3:
        return 'March';
      case 4:
        return 'April';
      case 5:
        return 'May';
      case 6:
        return 'June';
      case 7:
        return 'July';
      case 8:
        return 'August';
      case 9:
        return 'September';
      case 10:
        return 'October';
      case 11:
        return 'November';
      case 12:
        return 'December';
      default:
        return 'Unknown';
    }
  }

  String get shortMonthName {
    switch (month) {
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
        return 'Unknown';
    }
  }

  List<String> get weekDays =>
      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  String toString() {
    return 'CalendarMonth(year: $year, month: $month, days: ${days.length})';
  }
}
