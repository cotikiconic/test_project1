import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task.dart';

class FriendTaskService {
  static SupabaseClient get client => Supabase.instance.client;

  // Получение НЕ выполненных задач друга с сортировкой
  static Future<List<Task>> getFriendIncompleteTasks(String friendId) async {
    try {
      final response = await client
          .from('tasks')
          .select()
          .eq('user_id', friendId)
          .eq('is_completed', false)
          .order('is_priority', ascending: false) // Сначала приоритетные
          .order('due_date'); // Затем по дате

      return response
          .map((json) => Task.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting friend tasks: $e');
      return [];
    }
  }
}