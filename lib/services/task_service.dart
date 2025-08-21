import 'dart:math';
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/task_board.dart';
import 'storage_service.dart';

class TaskService {
  static final TaskService _instance = TaskService._internal();
  factory TaskService() => _instance;
  TaskService._internal();

  final List<Task> _tasks = [];
  final List<TaskBoard> _boards = TaskBoard.getDefaultBoards();
  final StorageService _storage = StorageService();

  List<Task> get allTasks => List.unmodifiable(_tasks);
  List<TaskBoard> get allBoards => List.unmodifiable(_boards);

  Future<void> initialize() async {
    final cachedTasks = await _storage.getCachedTasks();
    final cachedBoards = await _storage.getCachedBoards();

    if (cachedTasks.isNotEmpty && cachedBoards.isNotEmpty) {
      _tasks.clear();
      _tasks.addAll(cachedTasks);

      _boards.clear();
      _boards.addAll(cachedBoards);
    } else {
      addSampleTasks();
    }

    await _cacheData();
  }

  Future<void> _cacheData() async {
    await _storage.cacheTasks(_tasks);
    await _storage.cacheBoards(_boards);
  }

  Task createTask({
    required String title,
    String? description,
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
    List<String> tags = const [],
    Color? color,
  }) {
    final task = Task(
      id: _generateId(),
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      tags: tags,
      color: color,
      createdAt: DateTime.now(),
    );

    _tasks.add(task);
    _assignTaskToBoard(task);
    _cacheData();
    return task;
  }

  void updateTask(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;

      if (task.status != TaskStatus.completed) {
        _reassignTaskToBoard(task);
      }

      _cacheData();
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((task) => task.id == taskId);
    _removeTaskFromAllBoards(taskId);
    _cacheData();
  }

  void toggleTaskStatus(String taskId) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final newStatus = task.status == TaskStatus.completed
          ? TaskStatus.todo
          : TaskStatus.completed;

      final updatedTask = task.copyWith(
        status: newStatus,
        completedAt: newStatus == TaskStatus.completed ? DateTime.now() : null,
      );

      _tasks[index] = updatedTask;

      if (newStatus == TaskStatus.completed) {
        _moveTaskToCompletedBoard(taskId);
      } else {
        _reassignTaskToBoard(updatedTask);
      }

      _cacheData();
    }
  }

  void addTaskToBoard(String taskId, String boardId) {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final board = _boards.firstWhere((b) => b.id == boardId);

    _removeTaskFromAllBoards(taskId);

    final updatedBoard = board.copyWith(tasks: [...board.tasks, task]);

    final boardIndex = _boards.indexWhere((b) => b.id == boardId);
    if (boardIndex != -1) {
      _boards[boardIndex] = updatedBoard;
    }

    _cacheData();
  }

  void moveTaskToBoard(String taskId, String targetBoardId) {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final targetBoard = _boards.firstWhere((b) => b.id == targetBoardId);

    _removeTaskFromAllBoards(taskId);

    final updatedTargetBoard =
        targetBoard.copyWith(tasks: [...targetBoard.tasks, task]);

    final targetBoardIndex = _boards.indexWhere((b) => b.id == targetBoardId);
    if (targetBoardIndex != -1) {
      _boards[targetBoardIndex] = updatedTargetBoard;
    }

    _cacheData();
  }

  void moveCompletedTasksToCompletedBoard() {
    final completedTasks =
        _tasks.where((t) => t.status == TaskStatus.completed).toList();

    for (final task in completedTasks) {
      _moveTaskToCompletedBoard(task.id);
    }

    _cacheData();
  }

  void removeTaskFromBoard(String taskId, String boardId) {
    final boardIndex = _boards.indexWhere((b) => b.id == boardId);
    if (boardIndex != -1) {
      final board = _boards[boardIndex];
      final updatedTasks = board.tasks.where((t) => t.id != taskId).toList();
      _boards[boardIndex] = board.copyWith(tasks: updatedTasks);
      _cacheData();
    }
  }

  List<Task> getTasksByPriority(TaskPriority priority) {
    return _tasks.where((task) => task.priority == priority).toList();
  }

  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  List<Task> getOverdueTasks() {
    return _tasks.where((task) => task.isOverdue).toList();
  }

  List<Task> getTasksDueToday() {
    return _tasks.where((task) => task.isDueToday).toList();
  }

  List<Task> getTasksDueSoon() {
    return _tasks.where((task) => task.isDueSoon).toList();
  }

  List<Task> searchTasks(String query) {
    if (query.isEmpty) return [];

    final lowercaseQuery = query.toLowerCase();
    return _tasks.where((task) {
      return task.title.toLowerCase().contains(lowercaseQuery) ||
          (task.description?.toLowerCase().contains(lowercaseQuery) ?? false) ||
          task.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  List<Task> getTasksForDate(DateTime date) {
    final targetDate = DateTime(date.year, date.month, date.day);
    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      final taskDate = DateTime(
        task.dueDate!.year,
        task.dueDate!.month,
        task.dueDate!.day,
      );
      return taskDate == targetDate;
    }).toList();
  }

  List<Task> getTasksForDateRange(DateTime startDate, DateTime endDate) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);

    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      final taskDate = DateTime(
        task.dueDate!.year,
        task.dueDate!.month,
        task.dueDate!.day,
      );
      return taskDate.isAfter(start.subtract(const Duration(days: 1))) &&
          taskDate.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  Future<void> clearCache() async {
    await _storage.clearCache();
  }

  Future<Map<String, dynamic>> getCacheStats() async {
    return await _storage.getCacheStats();
  }

  Future<void> refreshFromCache() async {
    final cachedTasks = await _storage.getCachedTasks();
    final cachedBoards = await _storage.getCachedBoards();

    if (cachedTasks.isNotEmpty) {
      _tasks.clear();
      _tasks.addAll(cachedTasks);
    }

    if (cachedBoards.isNotEmpty) {
      _boards.clear();
      _boards.addAll(cachedBoards);
    }
  }

  String _generateId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        8,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  void _assignTaskToBoard(Task task) {
    if (task.status == TaskStatus.completed) {
      return;
    }

    if (task.isDueToday) {
      _addTaskToBoardById(task.id, 'today');
    } else if (task.priority == TaskPriority.high ||
        task.priority == TaskPriority.urgent) {
      _addTaskToBoardById(task.id, 'important');
    } else if (task.dueDate != null && task.dueDate!.isAfter(DateTime.now())) {
      _addTaskToBoardById(task.id, 'upcoming');
    } else {
      _addTaskToBoardById(task.id, 'upcoming');
    }
  }

  void _reassignTaskToBoard(Task task) {
    if (task.status == TaskStatus.completed) {
      return;
    }

    _removeTaskFromAllBoards(task.id);
    _assignTaskToBoard(task);
  }

  void _addTaskToBoardById(String taskId, String boardId) {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final boardIndex = _boards.indexWhere((b) => b.id == boardId);

    if (boardIndex != -1) {
      final board = _boards[boardIndex];
      if (!board.tasks.any((t) => t.id == taskId)) {
        _boards[boardIndex] = board.copyWith(tasks: [...board.tasks, task]);
      }
    }
  }

  void _removeTaskFromAllBoards(String taskId) {
    for (int i = 0; i < _boards.length; i++) {
      final board = _boards[i];
      final updatedTasks = board.tasks.where((t) => t.id != taskId).toList();
      _boards[i] = board.copyWith(tasks: updatedTasks);
    }
  }

  void _moveTaskToCompletedBoard(String taskId) {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final completedBoard = _boards.firstWhere((b) => b.id == 'completed');

    _removeTaskFromAllBoards(taskId);

    final updatedCompletedBoard = completedBoard.copyWith(
      tasks: [...completedBoard.tasks, task],
    );

    final completedBoardIndex = _boards.indexWhere((b) => b.id == 'completed');
    if (completedBoardIndex != -1) {
      _boards[completedBoardIndex] = updatedCompletedBoard;
    }
  }

  void addSampleTasks() {
    if (_tasks.isNotEmpty) return;

    final sampleTasks = [
      Task(
        id: _generateId(),
        title: 'Complete project proposal',
        description: 'Write and submit the quarterly project proposal',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        priority: TaskPriority.high,
        tags: ['work', 'proposal'],
        createdAt: DateTime.now(),
      ),
      Task(
        id: _generateId(),
        title: 'Buy groceries',
        description: 'Milk, bread, eggs, and vegetables',
        dueDate: DateTime.now(),
        priority: TaskPriority.medium,
        tags: ['personal', 'shopping'],
        createdAt: DateTime.now(),
      ),
      Task(
        id: _generateId(),
        title: 'Call dentist',
        description: 'Schedule annual checkup appointment',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        priority: TaskPriority.low,
        tags: ['health', 'appointment'],
        createdAt: DateTime.now(),
      ),
      Task(
        id: _generateId(),
        title: 'Review code changes',
        description: 'Code review for the new feature branch',
        dueDate: DateTime.now().add(const Duration(hours: 4)),
        priority: TaskPriority.urgent,
        tags: ['work', 'code-review'],
        createdAt: DateTime.now(),
      ),
    ];

    for (final task in sampleTasks) {
      _tasks.add(task);
      _assignTaskToBoard(task);
    }
  }
}
