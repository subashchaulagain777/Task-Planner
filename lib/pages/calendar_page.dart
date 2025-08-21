import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/calendar_providers.dart';
import '../widgets/calendar_widget.dart';
import '../widgets/day_view_widget.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  CalendarViewMode _viewMode = CalendarViewMode.month;

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final viewMode = ref.watch(calendarViewModeProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Calendar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // View mode toggle
          PopupMenuButton<CalendarViewMode>(
            icon: const Icon(Icons.view_agenda),
            onSelected: (CalendarViewMode mode) {
              ref.read(calendarViewModeProvider.notifier).state = mode;
              setState(() {
                _viewMode = mode;
              });
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<CalendarViewMode>(
                value: CalendarViewMode.month,
                child: Row(
                  children: [
                    Icon(Icons.calendar_view_month),
                    SizedBox(width: 8),
                    Text('Month View'),
                  ],
                ),
              ),
              const PopupMenuItem<CalendarViewMode>(
                value: CalendarViewMode.week,
                child: Row(
                  children: [
                    Icon(Icons.calendar_view_week),
                    SizedBox(width: 8),
                    Text('Week View'),
                  ],
                ),
              ),
              const PopupMenuItem<CalendarViewMode>(
                value: CalendarViewMode.day,
                child: Row(
                  children: [
                    Icon(Icons.calendar_view_day),
                    SizedBox(width: 8),
                    Text('Day View'),
                  ],
                ),
              ),
            ],
          ),
          // Today button
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              final now = DateTime.now();
              ref.read(selectedDateProvider.notifier).state = now;
              ref.read(currentMonthProvider.notifier).goToMonth(now);
            },
            tooltip: 'Go to Today',
          ),
        ],
      ),
      body: Column(
        children: [
          // View mode indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  _getViewModeIcon(_viewMode),
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _getViewModeText(_viewMode),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                // Quick navigation
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () {
                        _navigateView(_viewMode, -1);
                      },
                      tooltip: 'Previous',
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () {
                        _navigateView(_viewMode, 1);
                      },
                      tooltip: 'Next',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Main content based on view mode
          Expanded(child: _buildViewContent(_viewMode, selectedDate)),
        ],
      ),
    );
  }

  Widget _buildViewContent(CalendarViewMode viewMode, DateTime selectedDate) {
    switch (viewMode) {
      case CalendarViewMode.month:
        return const CalendarWidget();
      case CalendarViewMode.week:
        return _buildWeekView(selectedDate);
      case CalendarViewMode.day:
        return DayViewWidget(date: selectedDate);
    }
  }

  Widget _buildWeekView(DateTime selectedDate) {
    // Calculate week start (Monday)
    final weekStart = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Week header
          Container(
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
            child: Row(
              children: [
                Icon(
                  Icons.calendar_view_week,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Week of ${_formatDate(weekStart)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Week days
          Expanded(
            child: ListView.builder(
              itemCount: 7,
              itemBuilder: (context, index) {
                final date = weekStart.add(Duration(days: index));
                final isToday = _isSameDay(date, DateTime.now());
                final isSelected = _isSameDay(date, selectedDate);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isToday
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isToday ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      _getDayName(date.weekday),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      _formatDate(date),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: Colors.grey[400],
                    ),
                    onTap: () {
                      ref.read(selectedDateProvider.notifier).state = date;
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getViewModeIcon(CalendarViewMode mode) {
    switch (mode) {
      case CalendarViewMode.month:
        return Icons.calendar_view_month;
      case CalendarViewMode.week:
        return Icons.calendar_view_week;
      case CalendarViewMode.day:
        return Icons.calendar_view_day;
    }
  }

  String _getViewModeText(CalendarViewMode mode) {
    switch (mode) {
      case CalendarViewMode.month:
        return 'Month View';
      case CalendarViewMode.week:
        return 'Week View';
      case CalendarViewMode.day:
        return 'Day View';
    }
  }

  void _navigateView(CalendarViewMode mode, int direction) {
    final currentDate = ref.read(selectedDateProvider);

    switch (mode) {
      case CalendarViewMode.month:
        if (direction > 0) {
          ref
              .read(currentMonthProvider.notifier)
              .goToNextMonth(); // Update to use notifier method
        } else {
          ref
              .read(currentMonthProvider.notifier)
              .goToPreviousMonth(); // Update to use notifier method
        }
        break;
      case CalendarViewMode.week:
        final newDate = currentDate.add(Duration(days: 7 * direction));
        ref.read(selectedDateProvider.notifier).state = newDate;
        break;
      case CalendarViewMode.day:
        final newDate = currentDate.add(Duration(days: direction));
        ref.read(selectedDateProvider.notifier).state = newDate;
        break;
    }
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return '';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)}';
  }

  String _getMonthName(int month) {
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
        return '';
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
