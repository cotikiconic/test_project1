import 'package:flutter/material.dart';
import '../models/user.dart' as app_models;
import '../services/friend_task_service.dart';
import '../services/shared_task_service.dart';
import '../models/task.dart';
import '../models/shared_task.dart';
import 'add_shared_task_page.dart';

class FriendPage extends StatefulWidget {
  final app_models.User currentUser;
  final app_models.User friend;

  FriendPage({required this.currentUser, required this.friend});

  @override
  _FriendPageState createState() => _FriendPageState();
}

class _FriendPageState extends State<FriendPage> {
  List<SharedTask> _sharedTasks = [];
  List<Task> _friendIncompleteTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // Загружаем совместные задачи
    final sharedTasks = await SharedTaskService.getSharedTasks(
        widget.currentUser.id,
        widget.friend.id
    );

    // Загружаем НЕ выполненные задачи друга
    final friendTasks = await FriendTaskService.getFriendIncompleteTasks(widget.friend.id);

    setState(() {
      _sharedTasks = _sortSharedTasks(sharedTasks); // Применяем сортировку
      _friendIncompleteTasks = friendTasks;
      _isLoading = false;
    });
  }
  List<SharedTask> _sortSharedTasks(List<SharedTask> tasks) {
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
  void _addSharedTask() async {
    final newTask = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddSharedTaskPage(
          currentUser: widget.currentUser,
          friend: widget.friend,
        ),
      ),
    );

    if (newTask != null && newTask is SharedTask) {
      // Добавляем новую задачу и применяем сортировку
      setState(() {
        _sharedTasks.add(newTask);
        _sharedTasks = _sortSharedTasks(_sharedTasks);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Совместная задача добавлена'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Друг: ${widget.friend.name}'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            // Совместные задачи
            _buildSharedTasksSection(),
            SizedBox(height: 24),

            // Задачи друга
            _buildFriendTasksSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildSharedTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Совместные задачи',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            IconButton(
              icon: Icon(Icons.add, color: Colors.blue),
              onPressed: _addSharedTask,
              tooltip: 'Добавить совместную задачу',
            ),
          ],
        ),
        SizedBox(height: 12),

        _sharedTasks.isEmpty
            ? Column(
          children: [
            Icon(Icons.task, size: 64, color: Colors.grey[400]),
            SizedBox(height: 12),
            Text(
              'Совместных задач пока нет',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              'Создайте первую совместную задачу',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        )
            : Column(
          children: _sharedTasks.map((task) => _buildDismissibleSharedTaskItem(task)).toList(),
        ),
      ],
    );
  }

  Widget _buildFriendTaskItem(Task task) {
    final bool isOverdue = task.dueDate.isBefore(DateTime.now());

    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      color: isOverdue ? Color(0xFFFFF3E0) : Colors.white, // Подсветка просроченных
      child: ListTile(
        leading: task.isPriority
            ? Icon(Icons.star, color: Colors.amber)
            : Icon(Icons.radio_button_unchecked, color: Colors.grey),
        title: Text(
          task.title,
          style: TextStyle(
            color: isOverdue ? Colors.orange[800] : Colors.black,
            fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        subtitle: Text(
          'Срок: ${task.dueDate.day}.${task.dueDate.month}.${task.dueDate.year}${isOverdue ? ' (ПРОСРОЧЕНО)' : ''}',
          style: TextStyle(
            fontSize: 12,
            color: isOverdue ? Colors.orange[800] : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildFriendTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Текущие задачи друга', // Изменим заголовок
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),

        if (widget.friend.hideMyTasks)
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.visibility_off, color: Colors.orange),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Ваш друг скрыл свои задачи',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.orange[800],
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (_friendIncompleteTasks.isEmpty)
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(Icons.task, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text(
                  'У друга нет текущих задач', // Изменим текст
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: _friendIncompleteTasks.map((task) => _buildFriendTaskItem(task)).toList(),
          ),
      ],
    );
  }
  Widget _buildSharedTaskItem(SharedTask task) {
    final bool isOverdue = task.dueDate.isBefore(DateTime.now()) && !task.isCompleted;

    return Card(
      margin: EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      color: _getSharedTaskColor(task, isOverdue),
      child: Container(
        padding: EdgeInsets.all(12), // Уменьшаем внутренние отступы
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center, // Выравнивание по центру
          children: [
            // Контент задачи
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Заголовок и приоритет в одной строке
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 18, // Увеличиваем шрифт названия
                            fontWeight: FontWeight.w500,
                            decoration: task.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                            color: task.isCompleted ? Colors.grey : Colors.black,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8),
                      // Звездочка приоритета сразу после названия
                      if (task.isPriority && !task.isCompleted)
                        Icon(Icons.star, color: Colors.amber, size: 20),
                    ],
                  ),
                  SizedBox(height: 6),

                  // Описание (если есть)
                  if (task.description.isNotEmpty) ...[
                    Text(
                      task.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        // Описание НЕ зачеркиваем даже для выполненных задач
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6),
                  ],

                  // Дата
                  Text(
                    'Срок: ${task.dueDate.day}.${task.dueDate.month}.${task.dueDate.year}${isOverdue ? ' (ПРОСРОЧЕНО)' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue ? Colors.orange[800] : Colors.grey[600],
                      fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            // Чекбокс слева по центру
            Checkbox(
              value: task.isCompleted,
              onChanged: (value) => _toggleTaskCompletion(task, value ?? false),
            ),

          ],
        ),
      ),
    );
  }
  Widget _buildDismissibleSharedTaskItem(SharedTask task) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart, // Только свайп влево (для удаления)
      background: Container( // Фон при свайпе
        color: Colors.redAccent,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        child: Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      confirmDismiss: (direction) async {
        // Показываем диалог подтверждения удаления
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Удаление совместной задачи'),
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
      },
      onDismissed: (direction) async {
        // Удаляем задачу из БД
        final success = await SharedTaskService.deleteSharedTask(task.id);

        if (success) {
          // Удаляем задачу из локального списка
          setState(() {
            _sharedTasks.removeWhere((t) => t.id == task.id);
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Совместная задача удалена'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          // Если ошибка - показываем сообщение
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка удаления задачи'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
      child: _buildSharedTaskItem(task), // Используем нашу красивую карточку
    );
  }
// Метод для определения цвета карточки совместной задачи
  Color _getSharedTaskColor(SharedTask task, bool isOverdue) {
    if (task.isCompleted) {
      return Colors.grey[50]!; // Светло-серый для выполненных
    } else if (isOverdue) {
      return Color(0xFFFFF3E0); // Пастельно-оранжевый для просроченных
    } else if (task.isPriority) {
      return Color(0xFFF0F8FF); // Очень светлый голубой для приоритетных
    } else {
      return Colors.white; // Белый для обычных задач
    }
  }
  // Метод для переключения статуса выполнения
  Future<void> _toggleTaskCompletion(SharedTask task, bool isCompleted) async {
    final success = await SharedTaskService.toggleTaskCompletion(task.id, isCompleted);

    if (success && mounted) {
      setState(() {
        task.isCompleted = isCompleted;
        // Пересортируем задачи после изменения статуса
        _sharedTasks = _sortSharedTasks(_sharedTasks);
      });
    }
  }

  // Метод для переключения приоритета
  Future<void> _toggleTaskPriority(SharedTask task) async {
    final newPriority = !task.isPriority;
    final success = await SharedTaskService.toggleTaskPriority(task.id, newPriority);

    if (success && mounted) {
      setState(() {
        task.isPriority = newPriority;
        // Пересортируем задачи после изменения приоритета
        _sharedTasks = _sortSharedTasks(_sharedTasks);
      });
    }
  }
}