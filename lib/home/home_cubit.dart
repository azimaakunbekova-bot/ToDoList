
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/database/database.dart';
import 'package:todolist_flut/database/todo.dart';
import 'package:todolist_flut/home/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final AppDatabase database;

  HomeCubit({required this.database})
      : super(
          HomeState(
            tasksByDate: const {},
            completedByDate: const {},
            selectedDate: HomeState.normalizeDate(DateTime.now()),
            isDarkTheme: false,
          ),
        ) {
    loadTasks();
  }

  void loadTasks() {
    final todos = database.getTodoList();

    final Map<DateTime, List<Todo>> tasks = {};
    final Map<DateTime, Set<int>> completed = {};

    for (final todo in todos) {
      final date = DateTime.tryParse(todo.deadline);

      if (date == null) continue;

      final day = HomeState.normalizeDate(date);

      tasks.putIfAbsent(day, () => []);
      tasks[day]!.add(todo);

      if (todo.isDone) {
        completed.putIfAbsent(day, () => {});
        completed[day]!.add(tasks[day]!.length - 1);
      }
    }

    emit(
      state.copyWith(
        tasksByDate: tasks,
        completedByDate: completed,
      ),
    );
  }

  void changeTheme() {
    emit(state.copyWith(isDarkTheme: !state.isDarkTheme));
  }

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: HomeState.normalizeDate(date)));
  }

  void addTodo(String text) {
    final title = text.trim();
    if (title.length < 3) return;

    final date = HomeState.normalizeDate(state.selectedDate);

    final todo = Todo(
      id: DateTime.now().microsecondsSinceEpoch,
      title: title,
      isDone: false,
      deadline: date.toIso8601String().split('T').first,
      createdAt: DateTime.now().toIso8601String(),
    );

    database.addTodo(todo);
    loadTasks();
  }

  void toggleTaskCompleted(int index, bool? value) {
    final tasks = List<Todo>.from(state.currentTasks);

    if (index < 0 || index >= tasks.length) return;

    final todo = tasks[index];

    final updatedTodo = Todo(
      id: todo.id,
      title: todo.title,
      isDone: value == true,
      deadline: todo.deadline,
      createdAt: todo.createdAt,
    );

    database.updateTodo(updatedTodo);
    loadTasks();
  }

  void updateTodo(Todo todo) {
    database.updateTodo(todo);
    loadTasks();
  }

  void deleteTodo(int id) {
    database.deleteTodo(id);
    loadTasks();
  }

  void updateTaskAt({
    required DateTime date,
    required int index,
    required String newTitle,
  }) {
    final tasks = state.currentTasks;

    if (index < 0 || index >= tasks.length) return;

    final todo = tasks[index];

    updateTodo(
      Todo(
        id: todo.id,
        title: newTitle.trim(),
        isDone: todo.isDone,
        deadline: todo.deadline,
        createdAt: todo.createdAt,
      ),
    );
  }

  void deleteTaskAt({
    required DateTime date,
    required int index,
  }) {
    final tasks = state.tasksByDate[
            HomeState.normalizeDate(date)] ??
        [];

    if (index < 0 || index >= tasks.length) return;

    deleteTodo(tasks[index].id);
  }
}
