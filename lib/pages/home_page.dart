import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../services/shared_preferences_service.dart';
import '../services/supabase_service.dart';
import 'add_task_page.dart';
import 'settings_page.dart';
import 'edit_task_page.dart';
import 'friends_page.dart';

class HomePage extends StatefulWidget {
  final User user;

  HomePage({required this.user});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Task> _tasks = [];
  bool _isLoading = true;
  late User _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserAndTasks();
  }
  // Новый метод для загрузки пользователя и задач
  Future<void> _loadUserAndTasks() async {
    // Сначала загружаем пользователя из SharedPreferences
    final savedUser = await SharedPreferencesService.getUser();
    setState(() {
      _currentUser = savedUser ?? widget.user;
    });

    // Затем загружаем задачи
    _loadTasks();
  }
  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final tasks = await SupabaseService.getTasksByUserId(_currentUser.id);

    // Сортируем задачи
    setState(() {
      _tasks = _sortTasks(tasks);
      _isLoading = false;
    });
  }

  List<Task> _sortTasks(List<Task> tasks) {
    // Разделяем задачи на выполненные и невыполненные
    final incompleteTasks = tasks.where((task) => !task.isCompleted).toList();
    final completeTasks = tasks.where((task) => task.isCompleted).toList();

    // Сортируем невыполненные задачи
    incompleteTasks.sort((a, b) {
      // Приоритетные задачи выше
      if (a.isPriority && !b.isPriority) return -1;
      if (!a.isPriority && b.isPriority) return 1;

      // Затем сортируем по дате (ближайшие сначала)
      return a.dueDate.compareTo(b.dueDate);
    });

    // Сортируем выполненные задачи по дате завершения (новые сначала)
    completeTasks.sort((a, b) => b.dueDate.compareTo(a.dueDate));

    // Возвращаем: сначала невыполненные (отсортированные), потом выполненные
    return [...incompleteTasks, ...completeTasks];
  }

  void _toggleTaskCompletion(Task task) async {
    final newCompletionStatus = !task.isCompleted;

    final success = await SupabaseService.updateTaskCompletion(
        task.id,
        newCompletionStatus
    );

    if (success) {
      // Обновляем локальный объект
      setState(() {
        task.isCompleted = newCompletionStatus;
        // Пересортируем задачи
        _tasks = _sortTasks(_tasks);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newCompletionStatus ? 'Задача выполнена!' : 'Задача возобновлена'),
          backgroundColor: newCompletionStatus ? Colors.green : Colors.blue,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка обновления задачи'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
  void _showTaskDetails(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (task.isPriority)
                Icon(Icons.star, color: Colors.amber, size: 24),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 0),
                Text(
                  'Срок выполнения:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                Text(
                  '${task.dueDate.day}.${task.dueDate.month}.${task.dueDate.year}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 16),
                Text(
                  'Описание:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                Text(
                  task.description.isNotEmpty ? task.description : 'Описание отсутствует',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 0),
                if (task.description.isNotEmpty) SizedBox(height: 0),
              ],
            ),
          ),
          actions: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.edit, size: 20),
                    label: Text('Изменить'),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _editTask(task); // Используем тот же метод редактирования
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.delete, size: 20),
                    label: Text('Удалить'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _confirmDeleteTask(task);
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteTask(Task task) async {
    final shouldDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Удаление задачи'),
          content: Text('Вы точно хотите удалить задачу "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Удалить', style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      final success = await SupabaseService.deleteTask(task.id);
      if (success) {
        _loadTasks();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Задача удалена'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsets.only(left: 8), // Левее чем у задач, т.к. есть иконка
          child: Row(
            children: [
              Icon(Icons.list, size: 30,),
              SizedBox(width: 12),
              Text(
                _currentUser.name, // Используем обновляемого пользователя
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.people, size: 30,), // Иконка друзей
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FriendsPage(currentUser: _currentUser),
                ),
              );
            },
          ),
          Padding(
            padding: EdgeInsets.only(right: 12), // Точное совпадение с задачами
            child: IconButton(
              icon: Icon(Icons.settings_rounded, size: 30,),
                onPressed: () async {
                  final updatedUser = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SettingsPage(user: _currentUser),
                    ),
                  );

                  if (updatedUser != null) {
                    // Обновляем текущего пользователя и перезагружаем данные
                    setState(() {
                      _currentUser = updatedUser;
                    });

                    // Можно также перезагрузить задачи на всякий случай
                    _loadTasks();

                    print('User updated in home page: ${_currentUser.name}');
                  }
                },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
          ? Center(child: Text('Нет задач', style: TextStyle(fontSize: 18)))
          : ListView.builder(
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return _buildDismissibleTaskItem(task, index);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddTaskPage(user: widget.user)),
          );
          _loadTasks(); // Обновляем список после добавления задачи
        },
        child: Icon(Icons.add),
      ),
    );
  }
  Widget _buildDismissibleTaskItem(Task task, int index) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.horizontal, // Разрешаем свайп в обе стороны
      secondaryBackground: Container( // Свайп влево (для удаления)
        color: Colors.redAccent,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        child: Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      background: Container( // Свайп вправо (для редактирования)
        color: Colors.blue,
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 20),
        child: Icon(Icons.edit, color: Colors.white, size: 30),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Свайп влево - удаление
          return await showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Подтверждение удаления'),
                content: Text('Вы точно хотите удалить задачу "${task.title}"?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('Отмена'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text('Удалить', style: TextStyle(color: Colors.redAccent)),
                  ),
                ],
              );
            },
          );
        } else {
          // Свайп вправо - редактирование
          _editTask(task);
          return false; // Не удаляем задачу при редактировании
        }
      },
      onDismissed: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Удаляем задачу
          final success = await SupabaseService.deleteTask(task.id);
          if (success) {
            _loadTasks();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Задача удалена'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      },
      child: _buildTaskItem(task),
    );
  }
  void _editTask(Task task) async {
    final updatedTask = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTaskPage(task: task),
      ),
    );

    if (updatedTask != null) {
      // Обновляем список задач
      _loadTasks();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Задача обновлена'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
  Widget _buildTaskItem(Task task) {
    // Проверяем просрочена ли задача
    final bool isOverdue = task.dueDate.isBefore(DateTime.now()) && !task.isCompleted;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      color: _getTaskColor(task, isOverdue), // Добавляем цвет карточки
      child: InkWell(
        onTap: () => _showTaskDetails(context, task),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              // Левая часть: контент задачи
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Заголовок с приоритетом
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isCompleted ? Colors.grey : Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(width: 8),
                        if (task.isPriority && !task.isCompleted)
                          Icon(Icons.star, color: Colors.amber, size: 20),
                        if (isOverdue)
                          Icon(Icons.warning_amber, color: Colors.orange[700], size: 18),
                      ],
                    ),
                    SizedBox(height: 4),
                    // Дата
                    Text(
                      '${task.dueDate.day}.${task.dueDate.month}.${task.dueDate.year}${isOverdue ? ' (ПРОСРОЧЕНО)' : ''}',
                      style: TextStyle(
                        fontSize: 14,
                        color: isOverdue ? Colors.orange[800] : (task.isCompleted ? Colors.grey[600] : Colors.grey[700]),
                        fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),

                  ],
                ),
              ),
              // Правая часть: чекбокс
              SizedBox(width: 12),
              Checkbox(
                value: task.isCompleted,
                onChanged: (value) => _toggleTaskCompletion(task),
              ),
            ],
          ),
        ),
      ),
    );
  }

// Метод для определения цвета карточки
  Color _getTaskColor(Task task, bool isOverdue) {
    if (task.isCompleted) {
      return Colors.grey[50]!; // Светло-серый для выполненных
    } else if (isOverdue) {
      return Color(0xFFFFF3E0); // Пастельно-оранжевый для просроченных
    } else if (task.isPriority) {
      return Color(0xFFF0F8FF); // Очень светлый голубой для приоритетных
    } else {
      return Colors.white; // Белый для обычных задач
    }
  }}