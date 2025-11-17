import 'package:flutter/material.dart';
import '../models/user.dart' as app_models;
import '../models/shared_task.dart';
import '../services/shared_task_service.dart';

class AddSharedTaskPage extends StatefulWidget {
  final app_models.User currentUser;
  final app_models.User friend;

  AddSharedTaskPage({required this.currentUser, required this.friend});

  @override
  _AddSharedTaskPageState createState() => _AddSharedTaskPageState();
}

class _AddSharedTaskPageState extends State<AddSharedTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _dueDate = DateTime.now().add(Duration(days: 1));
  bool _isPriority = false;
  bool _isLoading = false;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _dueDate) {
      setState(() => _dueDate = picked);
    }
  }

  void _addSharedTask() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final task = SharedTask(
        id: '',
        title: _titleController.text,
        description: _descriptionController.text,
        dueDate: _dueDate,
        isCompleted: false,
        isPriority: _isPriority, // Исправлено: было false, теперь _isPriority
        creatorId: widget.currentUser.id,
        friendId: widget.friend.id,
        createdAt: DateTime.now(),
      );

      final newTask = await SharedTaskService.createSharedTask(task);

      if (newTask != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Совместная задача добавлена'),
            backgroundColor: Color(0xFF4CAF50),
          ),
        );
        Navigator.of(context).pop(newTask); // Возвращаем новую задачу
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка добавления задачи'),
            backgroundColor: Color(0xFFF44336),
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Новая совместная задача'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Информация о друге
              Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blue[100],
                        child: Icon(Icons.person, color: Colors.blue, size: 20),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Задача с ${widget.friend.name}',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              widget.friend.email,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Поля задачи
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Название задачи',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите название задачи';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Срок выполнения',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${_dueDate.day}.${_dueDate.month}.${_dueDate.year}'),
                      Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Описание (необязательно)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4, // Больше места для описания
              ),
              SizedBox(height: 16),

              SwitchListTile(
                title: Row(
                  children: [
                    Text(
                      'Высокий приоритет',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.star_rounded, color: Colors.amber, size: 24),
                  ],
                ),
                value: _isPriority,
                onChanged: (value) => setState(() => _isPriority = value),
              ),
              SizedBox(height: 24),

              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _addSharedTask,
                child: Text('Сохранить задачу'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}