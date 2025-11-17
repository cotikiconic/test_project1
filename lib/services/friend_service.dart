import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/friend.dart';
import '../models/user.dart' as app_models;

class FriendService {
  static SupabaseClient get client => Supabase.instance.client;

  // Генерация кода дружбы
  static String _generateFriendshipCode() {
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    return 'F${random.substring(random.length - 6)}';
  }

  // Создание заявки в друзья
  static Future<Friend?> createFriendshipRequest(String userId) async {
    try {
      final friendshipCode = _generateFriendshipCode();

      final response = await client
          .from('friends')
          .insert({
        'friendship_code': friendshipCode,
        'requester_id': userId,
        'status': 'pending',
      })
          .select()
          .single();

      return Friend.fromJson(response);
    } catch (e) {
      print('Error creating friendship request: $e');
      return null;
    }
  }

  // Альтернатива с filter
  static Future<bool> acceptFriendshipRequest(String friendshipCode, String receiverId) async {
    try {
      // Проверяем что заявка существует и еще не принята
      final existingRequest = await client
          .from('friends')
          .select()
          .eq('friendship_code', friendshipCode)
          .eq('status', 'pending')
          .filter('receiver_id', 'is', 'null') // Альтернативный вариант
          .single();

      if (existingRequest == null) {
        print('❌ Заявка не найдена, уже принята или код неверный');
        return false;
      }

      // Обновляем заявку - добавляем ID принимающего
      final response = await client
          .from('friends')
          .update({
        'receiver_id': receiverId,
        'status': 'accepted',
      })
          .eq('friendship_code', friendshipCode)
          .eq('status', 'pending')
          .filter('receiver_id', 'is', 'null'); // Альтернативный вариант

      print('✅ Заявка успешно принята');
      return true;

    } catch (e) {
      print('❌ Ошибка принятия заявки: $e');
      return false;
    }
  }
  // Получение списка друзей
  static Future<List<app_models.User>> getFriends(String userId) async {
    try {
      // Получаем друзей где пользователь отправитель
      final response1 = await client
          .from('friends')
          .select('''
            users:receiver_id(id, name, email, hide_my_tasks)
          ''')
          .eq('requester_id', userId)
          .eq('status', 'accepted');

      // Получаем друзей где пользователь получатель
      final response2 = await client
          .from('friends')
          .select('''
            users:requester_id(id, name, email, hide_my_tasks)
          ''')
          .eq('receiver_id', userId)
          .eq('status', 'accepted');

      List<app_models.User> friends = [];

      // Обрабатываем первый запрос
      if (response1 is List) {
        for (var item in response1) {
          if (item['users'] != null) {
            friends.add(app_models.User.fromJson(item['users']));
          }
        }
      }

      // Обрабатываем второй запрос
      if (response2 is List) {
        for (var item in response2) {
          if (item['users'] != null) {
            friends.add(app_models.User.fromJson(item['users']));
          }
        }
      }

      return friends;
    } catch (e) {
      print('Error getting friends: $e');
      return [];
    }
  }

  // Получение пользователя по коду дружбы - ИСПРАВЛЕННАЯ версия
  static Future<app_models.User?> getUserByFriendshipCode(String friendshipCode) async {
    try {
      final response = await client
          .from('friends')
          .select('''
          users:requester_id(id, name, email, hide_my_tasks)
        ''')
          .eq('friendship_code', friendshipCode)
          .eq('status', 'pending')
          .filter('receiver_id', 'is', 'null') // Исправлено на isFilter
          .single();

      if (response['users'] != null) {
        return app_models.User.fromJson(response['users']);
      }
      return null;
    } catch (e) {
      print('Error getting user by friendship code: $e');
      return null;
    }
  }

  // Получение активного кода дружбы пользователя
  static Future<String?> getActiveFriendshipCode(String userId) async {
    try {
      final response = await client
          .from('friends')
          .select('friendship_code')
          .eq('requester_id', userId)
          .eq('status', 'pending')
          .single();

      return response['friendship_code'];
    } catch (e) {
      print('Error getting active friendship code: $e');
      return null;
    }
  }
}