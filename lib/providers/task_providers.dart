import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../models/task_board.dart';
import '../services/task_service.dart';

final taskServiceProvider = Provider<TaskService>((ref) {
  return TaskService();
});

final tasksProvider = StateNotifierProvider<TasksNotifier, List<Task>>((ref) {
  return TasksNotifier(ref);
});

final taskBoardsProvider =
    StateNotifierProvider<TaskBoardsNotifier, List<TaskBoard>>((ref) {
  return TaskBoardsNotifier(ref);
});

final filteredTasksProvider = Provider.family<List<Task>, String>((ref, query) {
  final tasks = ref.watch(tasksProvider);

  if (query.isEmpty) return tasks;

  final lowercaseQuery = query.toLowerCase();
  return tasks.where((task) {
    return task.title.toLowerCase().contains(lowercaseQuery) ||
        (task.description?.toLowerCase().contains(lowercaseQuery) ?? false) ||
        task.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery));
  }).toList();
});

final taskStatsProvider = Provider<Map<String, int>>((ref) {
  final tasks = ref.watch(tasksProvider);

  final completedTasks =
      tasks.where((t) => t.status == TaskStatus.completed).length;
  final overdueTasks = tasks.where((t) => t.isOverdue).length;
  final todayTasks = tasks.where((t) => t.isDueToday).length;

  return {
    'total': tasks.length,
    'completed': completedTasks,
    'today': todayTasks,
    'overdue': overdueTasks,
  };
});

final tasksByPriorityProvider = Provider.family<List<Task>, TaskPriority>((
  ref,
  priority,
) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((task) => task.priority == priority).toList();
});

final overdueTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((task) => task.isOverdue).toList();
});

final tasksDueTodayProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((task) => task.isDueToday).toList();
});

class TasksNotifier extends StateNotifier<List<Task>> {
  final Ref _ref;

  TasksNotifier(this._ref) : super([]) {
    final service = _ref.read(taskServiceProvider);
    service.addSampleTasks();
    state = service.allTasks;
  }

  void addTask(Task task) {
    final service = _ref.read(taskServiceProvider);
    final createdTask = service.createTask(
      title: task.title,
      description: task.description,
      dueDate: task.dueDate,
      priority: task.priority,
      tags: task.tags,
      color: task.color,
    );

    state = [...state, createdTask];

    _ref.read(taskBoardsProvider.notifier).refreshBoards();
  }

  void updateTask(Task task) {
    final index = state.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      state = [...state]..[index] = task;
      _ref.read(taskServiceProvider).updateTask(task);
    }
  }

  void deleteTask(String taskId) {
    state = state.where((task) => task.id != taskId).toList();
    _ref.read(taskServiceProvider).deleteTask(taskId);
  }

  void toggleTaskStatus(String taskId) {
    final service = _ref.read(taskServiceProvider);
    service.toggleTaskStatus(taskId);

    state = service.allTasks;

    _ref.read(taskBoardsProvider.notifier).refreshBoards();
  }
}

class TaskBoardsNotifier extends StateNotifier<List<TaskBoard>> {
  final Ref _ref;

  TaskBoardsNotifier(this._ref) : super([]) {
    final service = _ref.read(taskServiceProvider);
    state = service.allBoards;
  }

  void moveTaskToBoard(String taskId, String boardId) {
    final service = _ref.read(taskServiceProvider);
    service.moveTaskToBoard(taskId, boardId);
    state = service.allBoards;
  }

  void organizeCompletedTasks() {
    final service = _ref.read(taskServiceProvider);
    service.moveCompletedTasksToCompletedBoard();
    state = service.allBoards;
  }

  void refreshBoards() {
    final service = _ref.read(taskServiceProvider);
    state = service.allBoards;
  }
}
