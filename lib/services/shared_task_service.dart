import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/shared_task.dart';

class SharedTaskService {
  static SupabaseClient get client => Supabase.instance.client;

  // Создание совместной задачи
  static Future<SharedTask?> createSharedTask(SharedTask task) async {
    try {
      final response = await client
          .from('shared_tasks')
          .insert({
        'title': task.title,
        'description': task.description,
        'due_date': task.dueDate.toIso8601String(),
        'is_completed': task.isCompleted,
        'is_priority': task.isPriority,
        'creator_id': task.creatorId,
        'friend_id': task.friendId,
      })
          .select()
          .single();

      return SharedTask.fromJson(response);
    } catch (e) {
      print('Error creating shared task: $e');
      return null;
    }
  }

  // Получение совместных задач между двумя пользователями
  static Future<List<SharedTask>> getSharedTasks(String userId, String friendId) async {
    try {
      final response = await client
          .from('shared_tasks')
          .select()
          .or('and(creator_id.eq.$userId,friend_id.eq.$friendId),and(creator_id.eq.$friendId,friend_id.eq.$userId)')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => SharedTask.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting shared tasks: $e');
      return [];
    }
  }

  // Обновление статуса выполнения задачи
  static Future<bool> toggleTaskCompletion(String taskId, bool isCompleted) async {
    try {
      await client
          .from('shared_tasks')
          .update({'is_completed': isCompleted})
          .eq('id', taskId);
      return true;
    } catch (e) {
      print('Error updating task completion: $e');
      return false;
    }
  }

  // Обновление приоритета задачи
  static Future<bool> toggleTaskPriority(String taskId, bool isPriority) async {
    try {
      await client
          .from('shared_tasks')
          .update({'is_priority': isPriority})
          .eq('id', taskId);
      return true;
    } catch (e) {
      print('Error updating task priority: $e');
      return false;
    }
  }
  // Удаление совместной задачи
  static Future<bool> deleteSharedTask(String taskId) async {
    try {
      await client
          .from('shared_tasks')
          .delete()
          .eq('id', taskId);

      return true;
    } catch (e) {
      print('Error deleting shared task: $e');
      return false;
    }
  }
}