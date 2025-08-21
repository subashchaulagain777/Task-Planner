import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/task_board.dart';
import 'task_card.dart';
import 'task_detail_dialog.dart';

class TaskBoardWidget extends StatefulWidget {
  final TaskBoard board;
  final Function(String taskId, String fromBoardId, String toBoardId)?
      onTaskMoved;
  final Function(String taskId)? onTaskStatusChanged;

  const TaskBoardWidget({
    super.key,
    required this.board,
    this.onTaskMoved,
    this.onTaskStatusChanged,
  });

  @override
  State<TaskBoardWidget> createState() => _TaskBoardWidgetState();
}

class _TaskBoardWidgetState extends State<TaskBoardWidget> {
  bool _isCompactView = false;

  void _toggleView() {
    setState(() {
      _isCompactView = !_isCompactView;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildBoardHeader(context),
          _buildTaskCountIndicator(),
          Expanded(
            child: DragTarget<Task>(
              onWillAccept: (data) => data != null,
              onAccept: (task) {
                if (widget.onTaskMoved != null) {
                  widget.onTaskMoved!(task.id, '', widget.board.id);
                }
              },
              builder: (context, candidateData, rejectedData) {
                return Container(
                  decoration: BoxDecoration(
                    color: candidateData.isNotEmpty
                        ? _getBoardColor().withOpacity(0.05)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _buildTasksList(context),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoardHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getBoardColor().withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getBoardColor(),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_getBoardIcon(), color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.board.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getBoardColor(),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${widget.board.tasks.length} tasks',
                  style: TextStyle(
                    fontSize: 12,
                    color: _getBoardColor().withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _toggleView,
            icon: Icon(
              _isCompactView ? Icons.view_agenda : Icons.view_list,
              color: _getBoardColor(),
              size: 20,
            ),
            tooltip: _isCompactView
                ? 'Switch to detailed view'
                : 'Switch to compact view',
            style: IconButton.styleFrom(
              backgroundColor: _getBoardColor().withOpacity(0.1),
              padding: const EdgeInsets.all(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCountIndicator() {
    final completedTasks = widget.board.tasks
        .where((t) => t.status == TaskStatus.completed)
        .length;
    final totalTasks = widget.board.tasks.length;

    if (totalTasks == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: totalTasks > 0 ? completedTasks / totalTasks : 0.0,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(_getBoardColor()),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              '$completedTasks/$totalTasks',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList(BuildContext context) {
    if (widget.board.tasks.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: widget.board.tasks.length,
        itemBuilder: (context, index) {
          final task = widget.board.tasks[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: _isCompactView
                ? GestureDetector(
                    onLongPress: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Long press and drag to move "${task.title}"'),
                          duration: const Duration(seconds: 1),
                          backgroundColor: _getBoardColor(),
                        ),
                      );
                    },
                    child: Draggable<Task>(
                      data: task,
                      feedback: Material(
                        elevation: 8,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.6,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: _getBoardColor(), width: 2),
                          ),
                          child: Text(
                            task.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      childWhenDragging: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Moving "${task.title}"...',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      child: _buildCompactTaskTile(task),
                    ),
                  )
                : Draggable<Task>(
                    data: task,
                    feedback: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.8,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _getBoardColor(), width: 2),
                        ),
                        child: Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    childWhenDragging: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Moving "${task.title}"...',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    child: TaskCard(
                      task: task,
                      onStatusChanged: () {
                        if (widget.onTaskStatusChanged != null) {
                          widget.onTaskStatusChanged!(task.id);
                        }
                      },
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getBoardColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              _getBoardIcon(),
              size: 32,
              color: _getBoardColor().withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first task to get started',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddTaskButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Add task to ${widget.board.title}'),
                backgroundColor: _getBoardColor(),
              ),
            );
          },
          icon: Icon(Icons.add, color: _getBoardColor()),
          label: Text(
            'Add Task',
            style: TextStyle(
              color: _getBoardColor(),
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _getBoardColor().withOpacity(0.1),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Color _getBoardColor() {
    switch (widget.board.type) {
      case TaskBoardType.important:
        return const Color(0xFFEF4444); // Red
      case TaskBoardType.upcoming:
        return const Color(0xFF3B82F6); // Blue
      case TaskBoardType.today:
        return const Color(0xFF10B981); // Green
      case TaskBoardType.completed:
        return const Color(0xFF6B7280); // Gray
      default:
        return const Color(0xFF6366F1); // Indigo
    }
  }

  IconData _getBoardIcon() {
    switch (widget.board.type) {
      case TaskBoardType.important:
        return Icons.priority_high;
      case TaskBoardType.upcoming:
        return Icons.schedule;
      case TaskBoardType.today:
        return Icons.today;
      case TaskBoardType.completed:
        return Icons.check_circle;
      default:
        return Icons.list;
    }
  }

  Widget _buildCompactTaskTile(Task task) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => TaskDetailDialog(
            task: task,
            onStatusChanged: () {
              if (widget.onTaskStatusChanged != null) {
                widget.onTaskStatusChanged!(task.id);
              }
              Navigator.of(context).pop();
            },
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _getPriorityColor(task.priority).withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: GestureDetector(
            onTap: () {
              if (widget.onTaskStatusChanged != null) {
                widget.onTaskStatusChanged!(task.id);
              }
            },
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: task.status == TaskStatus.completed
                    ? _getPriorityColor(task.priority)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: task.status == TaskStatus.completed
                      ? _getPriorityColor(task.priority)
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
          title: Text(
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
          subtitle: task.tags.isNotEmpty
              ? Text(
                  task.tags.take(2).join(', '),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _getPriorityColor(task.priority).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              task.priorityText,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: _getPriorityColor(task.priority),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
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
}
