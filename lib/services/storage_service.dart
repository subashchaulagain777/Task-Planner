import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/task_board.dart';

class StorageService {
  static const String _tasksKey = 'cached_tasks';
  static const String _boardsKey = 'cached_boards';
  static const String _lastSyncKey = 'last_sync_time';

  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // Cache tasks locally
  Future<void> cacheTasks(List<Task> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = tasks.map((task) => task.toJson()).toList();
      await prefs.setString(_tasksKey, jsonEncode(tasksJson));
      await prefs.setString(_lastSyncKey, DateTime.now().toIso8601String());
    } catch (e) {
      // Don't print error to avoid spam, just handle gracefully
      // The app will work without caching
    }
  }

  // Retrieve cached tasks
  Future<List<Task>> getCachedTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksString = prefs.getString(_tasksKey);

      if (tasksString != null) {
        final tasksJson = jsonDecode(tasksString) as List;
        return tasksJson.map((json) => Task.fromJson(json)).toList();
      }
    } catch (e) {
      // Don't print error to avoid spam, just handle gracefully
      // Return empty list if cache fails
    }

    return [];
  }

  // Cache task boards locally
  Future<void> cacheBoards(List<TaskBoard> boards) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final boardsJson = boards.map((board) => board.toJson()).toList();
      await prefs.setString(_boardsKey, jsonEncode(boardsJson));
    } catch (e) {
      // Don't print error to avoid spam, just handle gracefully
      // The app will work without caching
    }
  }

  // Retrieve cached boards
  Future<List<TaskBoard>> getCachedBoards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final boardsString = prefs.getString(_boardsKey);

      if (boardsString != null) {
        final boardsJson = jsonDecode(boardsString) as List;
        return boardsJson.map((json) => TaskBoard.fromJson(json)).toList();
      }
    } catch (e) {
      // Don't print error to avoid spam, just handle gracefully
      // Return empty list if cache fails
    }

    return [];
  }

  // Check if cache is fresh (less than 1 hour old)
  Future<bool> isCacheFresh() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSyncString = prefs.getString(_lastSyncKey);

      if (lastSyncString != null) {
        final lastSync = DateTime.parse(lastSyncString);
        final now = DateTime.now();
        final difference = now.difference(lastSync);

        // Cache is fresh if less than 1 hour old
        return difference.inHours < 1;
      }
    } catch (e) {
      // Don't print error to avoid spam, just handle gracefully
      // Return false if cache check fails
    }

    return false;
  }

  // Clear all cached data
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tasksKey);
      await prefs.remove(_boardsKey);
      await prefs.remove(_lastSyncKey);
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  // Get cache statistics
  Future<Map<String, dynamic>> getCacheStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksString = prefs.getString(_tasksKey);
      final boardsString = prefs.getString(_boardsKey);
      final lastSyncString = prefs.getString(_lastSyncKey);

      int taskCount = 0;
      int boardCount = 0;
      String lastSync = 'Never';

      if (tasksString != null) {
        final tasksJson = jsonDecode(tasksString) as List;
        taskCount = tasksJson.length;
      }

      if (boardsString != null) {
        final boardsJson = jsonDecode(boardsString) as List;
        boardCount = boardsJson.length;
      }

      if (lastSyncString != null) {
        final lastSyncTime = DateTime.parse(lastSyncString);
        lastSync =
            '${lastSyncTime.day}/${lastSyncTime.month}/${lastSyncTime.year} ${lastSyncTime.hour}:${lastSyncTime.minute}';
      }

      return {
        'taskCount': taskCount,
        'boardCount': boardCount,
        'lastSync': lastSync,
        'isFresh': await isCacheFresh(),
      };
    } catch (e) {
      print('Error getting cache stats: $e');
      return {
        'taskCount': 0,
        'boardCount': 0,
        'lastSync': 'Error',
        'isFresh': false,
      };
    }
  }
}
