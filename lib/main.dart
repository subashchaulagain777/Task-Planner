import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'performance_config.dart';
import 'services/task_service.dart';
import 'models/task.dart';
import 'models/task_board.dart';
import 'widgets/task_card.dart';
import 'widgets/task_board_widget.dart';
import 'widgets/add_task_dialog.dart';
import 'pages/calendar_page.dart';
import 'providers/task_providers.dart';
import 'widgets/cache_status_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PerformanceConfig.initialize();

  // Initialize TaskService with caching
  final taskService = TaskService();
  await taskService.initialize();

  runApp(const ProviderScope(child: PlannerApp()));
}

class PlannerApp extends StatelessWidget {
  const PlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Planner App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF1F2937),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
        ),
      ),
      home: const PlannerHomePage(),
    );
  }
}

class PlannerHomePage extends ConsumerStatefulWidget {
  const PlannerHomePage({super.key});

  @override
  ConsumerState<PlannerHomePage> createState() => _PlannerHomePageState();
}

class _PlannerHomePageState extends ConsumerState<PlannerHomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  void _addNewTask() async {
    final task = await showDialog<Task>(
      context: context,
      builder: (context) => const AddTaskDialog(),
    );

    if (task != null) {
      ref.read(tasksProvider.notifier).addTask(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final boards = ref.watch(taskBoardsProvider);
    final allTasks = ref.watch(tasksProvider);
    final filteredBoards = _searchQuery.isEmpty
        ? boards
        : boards.map((board) {
            final filteredTasks = board.tasks.where((task) {
              return task.title.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ) ||
                  (task.description?.toLowerCase().contains(
                            _searchQuery.toLowerCase(),
                          ) ??
                      false) ||
                  task.tags.any(
                    (tag) =>
                        tag.toLowerCase().contains(_searchQuery.toLowerCase()),
                  );
            }).toList();
            return board.copyWith(tasks: filteredTasks);
          }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildModernHeader(context),
            _buildSearchAndStats(ref),
            Expanded(
              child: _searchQuery.isEmpty
                  ? _buildSideBySideBoards(context, ref, boards)
                  : _buildSearchResults(context, ref, filteredBoards),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(context),
    );
  }

  Widget _buildModernHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Top row with title and actions
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Planner',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Organize your life, one task at a time',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                // Action buttons
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.auto_fix_high,
                            color: Colors.white),
                        onPressed: () {
                          // Organize completed tasks
                          ref
                              .read(taskBoardsProvider.notifier)
                              .organizeCompletedTasks();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Completed tasks organized!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        tooltip: 'Organize Tasks',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.storage, color: Colors.white),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => Dialog(
                              child: Container(
                                constraints:
                                    const BoxConstraints(maxWidth: 400),
                                child: const CacheStatusWidget(),
                              ),
                            ),
                          );
                        },
                        tooltip: 'Cache Info',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.calendar_month,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const CalendarPage(),
                            ),
                          );
                        },
                        tooltip: 'Calendar View',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () {
                          FocusScope.of(context).requestFocus(FocusNode());
                        },
                        tooltip: 'Search',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndStats(WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search field - always visible
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.grey.shade500,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.grey.shade500,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Statistics cards - only show when not searching
          if (_searchQuery.isEmpty) ...[
            Text(
              'Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            // Statistics cards - using Wrap for responsiveness
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildStatCard(
                  'Total Tasks',
                  '${ref.watch(taskStatsProvider)['total'] ?? 0}',
                  Icons.task_alt,
                  const Color(0xFF6366F1),
                ),
                _buildStatCard(
                  'Completed',
                  '${ref.watch(taskStatsProvider)['completed'] ?? 0}',
                  Icons.check_circle,
                  const Color(0xFF10B981),
                ),
                _buildStatCard(
                  'Due Today',
                  '${ref.watch(taskStatsProvider)['today'] ?? 0}',
                  Icons.today,
                  const Color(0xFFF59E0B),
                ),
                _buildStatCard(
                  'Overdue',
                  '${ref.watch(taskStatsProvider)['overdue'] ?? 0}',
                  Icons.warning,
                  const Color(0xFFEF4444),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 80,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSideBySideBoards(
    BuildContext context,
    WidgetRef ref,
    List<TaskBoard> boards,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use SingleChildScrollView for horizontal scrolling on small screens
        if (constraints.maxWidth < 800) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: boards.map((board) {
                return Container(
                  width: 300,
                  margin: const EdgeInsets.only(right: 16),
                  child: TaskBoardWidget(
                    board: board,
                    onTaskMoved: (taskId, fromBoardId, toBoardId) {
                      // Find the source board by looking at all boards
                      String? actualFromBoardId;
                      for (final b in boards) {
                        if (b.tasks.any((task) => task.id == taskId)) {
                          actualFromBoardId = b.id;
                          break;
                        }
                      }
                      if (actualFromBoardId != null &&
                          actualFromBoardId != toBoardId) {
                        ref
                            .read(taskBoardsProvider.notifier)
                            .moveTaskToBoard(taskId, toBoardId);
                      }
                    },
                    onTaskStatusChanged: (taskId) {
                      ref.read(tasksProvider.notifier).toggleTaskStatus(taskId);
                    },
                  ),
                );
              }).toList(),
            ),
          );
        } else {
          // Use regular Row for larger screens
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: boards.map((board) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 16),
                    child: TaskBoardWidget(
                      board: board,
                      onTaskMoved: (taskId, fromBoardId, toBoardId) {
                        // Find the source board by looking at all boards
                        String? actualFromBoardId;
                        for (final b in boards) {
                          if (b.tasks.any((task) => task.id == taskId)) {
                            actualFromBoardId = b.id;
                            break;
                          }
                        }
                        if (actualFromBoardId != null &&
                            actualFromBoardId != toBoardId) {
                          ref
                              .read(taskBoardsProvider.notifier)
                              .moveTaskToBoard(taskId, toBoardId);
                        }
                      },
                      onTaskStatusChanged: (taskId) {
                        ref
                            .read(tasksProvider.notifier)
                            .toggleTaskStatus(taskId);
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }
      },
    );
  }

  Widget _buildSearchResults(
    BuildContext context,
    WidgetRef ref,
    List<TaskBoard> filteredBoards,
  ) {
    final allFilteredTasks = <Task>[];
    for (final board in filteredBoards) {
      allFilteredTasks.addAll(board.tasks);
    }

    if (allFilteredTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                Icons.search_off,
                size: 64,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No tasks found for "$_searchQuery"',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching with different keywords',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(20),
      child: ListView.builder(
        itemCount: allFilteredTasks.length,
        itemBuilder: (context, index) {
          final task = allFilteredTasks[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: TaskCard(
              task: task,
              onStatusChanged: () {
                ref.read(tasksProvider.notifier).toggleTaskStatus(task.id);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: _addNewTask,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Task',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
