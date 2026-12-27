import 'package:hive/hive.dart';
import 'package:todolist_flut/database/todo.dart';

class AppDatabase {
  final Box box = Hive.box('todoBox');

  List<Todo> _todoList = [];

  AppDatabase() {
    loadTodos();
  }

  void _saveTodos() {
    final data = _todoList.map((todo) {
      return {
        'id': todo.id,
        'title': todo.title,
        'isDone': todo.isDone,
        'deadline': todo.deadline,
        'createdAt': todo.createdAt,
      };
    }).toList();

    box.put('todos', data);
  }

  void loadTodos() {
    final data = box.get('todos', defaultValue: []);
    _todoList = List.from(data).map((e) {
      return Todo(
        id: e['id'],
        title: e['title'],
        isDone: e['isDone'],
        deadline: e['deadline'],
        createdAt: e['createdAt'],
      );
    }).toList();
  }

  void addTodo(Todo todo) {
    _todoList.insert(0, todo);
    _saveTodos();
  }

  List<Todo> getTodoList() {
    return _todoList;
  }

  void updateTodo(Todo updatedTodo) {
    final index = _todoList.indexWhere((todo) => todo.id == updatedTodo.id);
    if (index != -1) {
      _todoList[index] = updatedTodo;
      _saveTodos();
    }
  }

  void deleteTodo(int id) {
    _todoList.removeWhere((todo) => todo.id == id);
    _saveTodos();
  }
}