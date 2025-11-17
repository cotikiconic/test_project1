import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as app_models;
import '../models/task.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  // User operations
  static Future<app_models.User?> getUserByEmail(String email) async {
    try {
      final response = await client
          .from('users')
          .select()
          .eq('email', email);

      if (response.isEmpty) {
        return null;
      }

      return app_models.User.fromJson(response[0]);
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  static Future<app_models.User?> createUser(app_models.User user) async {
    try {
      final response = await client
          .from('users')
          .insert({
        'name': user.name,
        'email': user.email,
        'password': user.password,
      })
          .select()
          .single();

      return app_models.User.fromJson(response);
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  // Task operations
  static Future<List<Task>> getTasksByUserId(String userId) async {
    try {
      final response = await client
          .from('tasks')
          .select()
          .eq('user_id', userId); // Убрали .order('due_date')

      return response
          .map((json) => Task.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting tasks: $e');
      return [];
    }
  }

  static Future<Task?> createTask(Task task) async {
    try {
      final response = await client
          .from('tasks')
          .insert({
        'title': task.title,
        'description': task.description,
        'due_date': task.dueDate.toIso8601String(),
        'is_priority': task.isPriority,
        'user_id': task.userId,
        'is_completed': task.isCompleted,
      })
          .select()
          .single();

      return Task.fromJson(response);
    } catch (e) {
      print('Error creating task: $e');
      return null;
    }
  }

  static Future<bool> updateTaskCompletion(String taskId, bool isCompleted) async {
    try {
      await client
          .from('tasks')
          .update({'is_completed': isCompleted})
          .eq('id', taskId);

      return true;
    } catch (e) {
      print('Error updating task: $e');
      return false;
    }
  }
  static Future<bool> deleteTask(String taskId) async {
    try {
      await client
          .from('tasks')
          .delete()
          .eq('id', taskId);

      return true;
    } catch (e) {
      print('Error deleting task: $e');
      return false;
    }
  }
  static Future<bool> updateUser(app_models.User user) async {
    try {
      await client
          .from('users')
          .update({
        'name': user.name,
        'email': user.email,
        'password': user.password,
        'hide_my_tasks': user.hideMyTasks,
      })
          .eq('id', user.id);

      print('User updated: ${user.name}, hide_my_tasks: ${user.hideMyTasks}');
      return true;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }
  static Future<bool> updateTask(Task task) async {
    try {
      await client
          .from('tasks')
          .update({
        'title': task.title,
        'description': task.description,
        'due_date': task.dueDate.toIso8601String(),
        'is_priority': task.isPriority,
        'is_completed': task.isCompleted,
      })
          .eq('id', task.id);

      return true;
    } catch (e) {
      print('Error updating task: $e');
      return false;
    }
  }
  // Обновление только видимости задач пользователя
  static Future<bool> updateUserVisibility(String userId, bool hideMyTasks) async {
    try {
      await client
          .from('users')
          .update({
        'hide_my_tasks': hideMyTasks,
      })
          .eq('id', userId);

      print('User visibility updated: $userId, hide_my_tasks: $hideMyTasks');
      return true;
    } catch (e) {
      print('Error updating user visibility: $e');
      return false;
    }
  }
}