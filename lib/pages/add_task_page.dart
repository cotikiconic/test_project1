import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../services/supabase_service.dart';

class AddTaskPage extends StatefulWidget {
  final User user;

  AddTaskPage({required this.user});

  @override
  _AddTaskPageState createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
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

  void _addTask() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final task = Task(
        id: '',
        title: _titleController.text,
        description: _descriptionController.text,
        dueDate: _dueDate,
        isPriority: _isPriority,
        userId: widget.user.id,
      );

      final newTask = await SupabaseService.createTask(task);

      if (newTask != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Новая задача добавлена')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка добавления задачи')),
        );
      }

      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Новая задача', textAlign: TextAlign.center),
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
                maxLines: 3,
              ),
              SizedBox(height: 16),
              SwitchListTile(
                title: Row(
                  children: [
                    Text(
                      'Высокий приоритет',
                      style: TextStyle(
                        fontSize: 16, // Увеличиваем шрифт
                        fontWeight: FontWeight.w500, // Можно добавить жирность
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.star_rounded, color: Colors.amber, size: 24),
                  ],
                ),
                subtitle: Text('Приоритетные задачи помечаются звездочкой и показываются первыми'),
                value: _isPriority,
                onChanged: (value) => setState(() => _isPriority = value),
              ),
              SizedBox(height: 24),
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _addTask,
                child: Text('Добавить задачу'),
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