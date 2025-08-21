import 'package:flutter/material.dart';
import 'task.dart';

enum TaskBoardType { important, upcoming, today, completed }

class TaskBoard {
  final String id;
  final String title;
  final String description;
  final TaskBoardType type;
  final List<Task> tasks;
  final Color? color;
  final IconData? icon;

  const TaskBoard({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.tasks = const [],
    this.color,
    this.icon,
  });

  TaskBoard copyWith({
    String? id,
    String? title,
    String? description,
    TaskBoardType? type,
    List<Task>? tasks,
    Color? color,
    IconData? icon,
  }) {
    return TaskBoard(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      tasks: tasks ?? this.tasks,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.index,
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'color': color?.value,
      'icon': icon?.codePoint,
    };
  }

  factory TaskBoard.fromJson(Map<String, dynamic> json) {
    return TaskBoard(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      type: TaskBoardType.values[json['type'] as int],
      tasks: (json['tasks'] as List)
          .map((taskJson) => Task.fromJson(taskJson))
          .toList(),
      color: json['color'] != null ? Color(json['color'] as int) : null,
      icon: json['icon'] != null
          ? IconData(json['icon'] as int, fontFamily: 'MaterialIcons')
          : null,
    );
  }

  static List<TaskBoard> getDefaultBoards() {
    return [
      const TaskBoard(
        id: 'important',
        title: 'Important',
        description: 'High priority and urgent tasks',
        type: TaskBoardType.important,
      ),
      const TaskBoard(
        id: 'upcoming',
        title: 'Upcoming',
        description: 'Tasks scheduled for future dates',
        type: TaskBoardType.upcoming,
      ),
      const TaskBoard(
        id: 'today',
        title: 'Today',
        description: 'Tasks due today',
        type: TaskBoardType.today,
      ),
      const TaskBoard(
        id: 'completed',
        title: 'Completed',
        description: 'Finished tasks',
        type: TaskBoardType.completed,
      ),
    ];
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskBoard && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'TaskBoard(id: $id, title: $title, taskCount: ${tasks.length})';
  }
}
