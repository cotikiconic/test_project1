import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user.dart' as app_models;
import '../services/friend_service.dart';
import 'friend_page.dart';

class FriendsPage extends StatefulWidget {
  final app_models.User currentUser;

  FriendsPage({required this.currentUser});

  @override
  _FriendsPageState createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  List<app_models.User> _friends = [];
  String? _friendshipCode;
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadFriends();
    await _loadActiveFriendshipCode();
  }

  Future<void> _loadFriends() async {
    setState(() => _isLoading = true);
    final friends = await FriendService.getFriends(widget.currentUser.id);
    setState(() {
      _friends = friends;
      _isLoading = false;
    });
  }

  Future<void> _loadActiveFriendshipCode() async {
    final code = await FriendService.getActiveFriendshipCode(widget.currentUser.id);
    setState(() {
      _friendshipCode = code;
    });
  }

  Future<void> _generateFriendshipCode() async {
    final newFriendRequest = await FriendService.createFriendshipRequest(widget.currentUser.id);
    if (newFriendRequest != null) {
      setState(() {
        _friendshipCode = newFriendRequest.friendshipCode;
      });

      // Копируем код в буфер обмена
      await Clipboard.setData(ClipboardData(text: _friendshipCode!));

      /*ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Код скопирован в буфер обмена! Передайте его другу.'),
          backgroundColor: Colors.greenAccent,
        ),
      );*/
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка создания кода'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _useFriendshipCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Введите код дружбы'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    final user = await FriendService.getUserByFriendshipCode(code);
    if (user != null) {
      _showAddFriendDialog(user, code);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Код не найден или устарел'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showAddFriendDialog(app_models.User friend, String code) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Добавить в друзья?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Имя: ${friend.name}'),
              Text('Почта: ${friend.email}'),
              SizedBox(height: 8),
              Text(
                'Этот пользователь хочет добавить вас в друзья',
                style: TextStyle(color: Colors.grey[600]),
              ),
              SizedBox(height: 4),
              Text(
                'Код: $code', // Добавляем отображение кода для отладки
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _acceptFriendship(code); // Передаем код, а не ID пользователя
              },
              child: Text('Добавить в друзья'),
            ),
          ],
        );
      },
    );
  }
  Future<void> _acceptFriendship(String code) async {
    print('=== ПРИНЯТИЕ ЗАЯВКИ ===');
    print('Код: $code');
    print('ID принимающего (я): ${widget.currentUser.id}');

    final success = await FriendService.acceptFriendshipRequest(code, widget.currentUser.id);

    print('Результат принятия заявки: $success');

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Друг успешно добавлен!'),
          backgroundColor: Colors.green,
        ),
      );
      _loadFriends(); // Обновляем список друзей
      _codeController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка добавления друга. Возможно код устарел'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Мои друзья'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Генерация кода дружбы
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Код дружбы',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _friendshipCode != null
                                ? () async {
                              await Clipboard.setData(ClipboardData(text: _friendshipCode!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Код скопирован!')),
                              );
                            }
                                : null,
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _friendshipCode ?? 'Код не сгенерирован',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _friendshipCode != null ? Colors.black : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _generateFriendshipCode,
                          child: Text('Сгенерировать'),
                        ),
                      ],
                    ),
                    if (_friendshipCode != null) ...[
                      SizedBox(height: 8),
                      Text(
                        'Передайте этот код другу, чтобы он мог добавить вас',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),

            // Ввод кода дружбы
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Добавить друга',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _codeController,
                            decoration: InputDecoration(
                              hintText: 'Введите код друга',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _useFriendshipCode,
                          child: Text('Добавить'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),

            // Список друзей
            Text(
              'Мои друзья',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),

            _isLoading
                ? Center(child: CircularProgressIndicator())
                : _friends.isEmpty
                ? Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'У вас пока нет друзей',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      'Добавьте друзей с помощью кодов',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            )
                : Expanded(
              child: RefreshIndicator(
                onRefresh: _loadData,
                child: ListView.builder(
                  itemCount: _friends.length,
                  itemBuilder: (context, index) {
                    final friend = _friends[index];
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue[100],
                          child: Icon(Icons.person, color: Colors.blue),
                        ),
                        title: Text(friend.name),
                        subtitle: Text(friend.email),
                        trailing: Icon(
                          friend.hideMyTasks ? Icons.visibility_off : Icons.visibility,
                          color: friend.hideMyTasks ? Colors.grey : Colors.green,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FriendPage(
                                currentUser: widget.currentUser,
                                friend: friend,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}