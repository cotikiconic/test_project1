import 'package:flutter/material.dart';
import '../models/user.dart' as app_models;
import '../services/supabase_service.dart';
import '../services/shared_preferences_service.dart';
import 'login_page.dart';

class SettingsPage extends StatefulWidget {
  final app_models.User user;

  SettingsPage({required this.user});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _hideMyTasks = false; // Добавляем переменную для видимости задач

  @override
  void initState() {
    super.initState();
    // Загружаем данные из переданного пользователя
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _passwordController = TextEditingController(text: widget.user.password);
    _hideMyTasks = widget.user.hideMyTasks; // Загружаем настройку видимости
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Создаем обновленного пользователя
      final updatedUser = app_models.User(
        id: widget.user.id,
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      // Обновляем пользователя в БД
      final success = await SupabaseService.updateUser(updatedUser);

      if (success) {
        // Обновляем в SharedPreferences
        await SharedPreferencesService.saveUser(updatedUser);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Изменения успешно сохранены'),
            backgroundColor: Color(0xFF4CAF50), // Акцентный зеленый
            behavior: SnackBarBehavior.floating,
          ),
        );

        setState(() => _isLoading = false);

        // Возвращаем обновленного пользователя на главную страницу
        Navigator.of(context).pop(updatedUser);
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка сохранения изменений'),
            backgroundColor: Color(0xFFF44336), // Акцентный красный
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Новый метод для немедленного сохранения настройки видимости
  Future<void> _updateTasksVisibility(bool newValue) async {
    setState(() {
      _hideMyTasks = newValue;
    });

    // Немедленно сохраняем ТОЛЬКО настройку видимости в БД
    final success = await SupabaseService.updateUserVisibility(
        widget.user.id,
        newValue
    );

    if (success) {
      // Обновляем текущего пользователя
      final updatedUser = app_models.User(
        id: widget.user.id,
        name: widget.user.name,
        email: widget.user.email,
        password: widget.user.password,
        hideMyTasks: newValue,
      );

      // Также обновляем в SharedPreferences
      await SharedPreferencesService.saveUser(updatedUser);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              newValue
                  ? '❌ Ваши задачи скрыты от друзей'
                  : '✅ Ваши друзья могут просматривать ваши задачи',
          ),
          backgroundColor: Color(0xFF4CAF50),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      // Если ошибка - возвращаем предыдущее значение
      setState(() {
        _hideMyTasks = !newValue;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка сохранения настроек видимости'),
          backgroundColor: Color(0xFFF44336),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  void _logout() async {
    // Показываем диалог подтверждения
    final shouldLogout = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Выход из аккаунта'),
          content: Text('Вы уверены, что хотите выйти?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Выйти',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      // Очищаем данные пользователя
      await SharedPreferencesService.clearUser();

      // Закрываем все окна и переходим на страницу авторизации
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
            (route) => false, // Удаляем все маршруты из стека
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Настройки профиля'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Иконка пользователя
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue[400],
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 24),

              // Поле имени
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Имя',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите имя';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Поле почты
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Почта',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите почту';
                  }
                  if (!value.contains('@')) {
                    return 'Введите корректную почту';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Поле пароля с возможностью показать/скрыть
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Пароль',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey[600],
                    ),
                    onPressed: _togglePasswordVisibility,
                  ),
                ),
                obscureText: !_isPasswordVisible,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите пароль';
                  }
                  if (value.length < 6) {
                    return 'Пароль должен быть не менее 6 символов';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32),
              // Переключатель видимости задач для друзей
              Card(
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.people,
                            color: Colors.blue[400],
                            size: 24,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Видимость задач для друзей',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Switch(
                            value: !_hideMyTasks,
                            onChanged: (value) {
                              _updateTasksVisibility(!value);
                            },
                            activeColor: Colors.blue[400],
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        _hideMyTasks
                            ? '❌ Ваши задачи скрыты от друзей'
                            : '✅ Ваши друзья могут просматривать ваши задачи',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: 24),

              // Кнопка сохранения
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _saveChanges,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text(
                    'Сохранить изменения',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.blue[400],
                  foregroundColor: Colors.white,
                ),
              ),
              // Добавляем кнопку выхода
              Spacer(), // Это займет все доступное пространство
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 16),
                child: OutlinedButton.icon(
                  icon: Icon(Icons.exit_to_app, size: 20),
                  label: Text('Выйти из аккаунта'),
                  onPressed: _logout,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    foregroundColor: Colors.red[400],
                    side: BorderSide(color: Colors.red[400]!),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}