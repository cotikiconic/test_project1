import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart' as app_models;

class SharedPreferencesService {
  static const String _userKey = 'current_user';

  static Future<void> saveUser(app_models.User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.id);
    await prefs.setString('user_name', user.name);
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_password', user.password);
    print('User saved to SharedPreferences: ${user.name}');
  }

  static Future<app_models.User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    final userName = prefs.getString('user_name');
    final userEmail = prefs.getString('user_email');
    final userPassword = prefs.getString('user_password');

    if (userId != null && userName != null && userEmail != null && userPassword != null) {
      print('User loaded from SharedPreferences: $userName');
      return app_models.User(
        id: userId,
        name: userName,
        email: userEmail,
        password: userPassword,
      );
    }
    print('No user found in SharedPreferences');
    return null;
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
  }
}