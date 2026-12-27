import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/database/database.dart';
import 'package:todolist_flut/home/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final AppDatabase? database;

  HomeCubit({this.database})
      : super(
          HomeState(
            tasksByDate: const {},
            completedByDate: const {},
            selectedDate: HomeState.normalizeDate(DateTime.now()),
            isDarkTheme: false,
          ),
        );

  void changeTheme() {
    emit(state.copyWith(isDarkTheme: !state.isDarkTheme));
  }

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: HomeState.normalizeDate(date)));
  }

  void addTodo(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final day = HomeState.normalizeDate(state.selectedDate);
    final updatedTasks = Map<DateTime, List<String>>.from(state.tasksByDate);
    final updatedCompleted =
        Map<DateTime, Set<int>>.from(state.completedByDate);

    final dayTasks = List<String>.from(updatedTasks[day] ?? const []);
    final dayCompleted =
        (updatedCompleted[day] ?? const <int>{}).map((i) => i + 1).toSet();

    dayTasks.insert(0, trimmed);
    updatedTasks[day] = dayTasks;
    updatedCompleted[day] = dayCompleted;

    emit(
      state.copyWith(
        tasksByDate: updatedTasks,
        completedByDate: updatedCompleted,
      ),
    );
  }

  void toggleTaskCompleted(int index, bool? value) {
    final day = HomeState.normalizeDate(state.selectedDate);
    final updatedCompleted =
        Map<DateTime, Set<int>>.from(state.completedByDate);
    final dayCompleted = Set<int>.from(updatedCompleted[day] ?? const <int>{});

    if (value == true) {
      dayCompleted.add(index);
    } else {
      dayCompleted.remove(index);
    }

    updatedCompleted[day] = dayCompleted;
    emit(state.copyWith(completedByDate: updatedCompleted));
  }

  void updateTaskAt({
    required DateTime date,
    required int index,
    required String newTitle,
  }) {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;

    final day = HomeState.normalizeDate(date);
    final updatedTasks = Map<DateTime, List<String>>.from(state.tasksByDate);
    final dayTasks = List<String>.from(updatedTasks[day] ?? const []);
    if (index < 0 || index >= dayTasks.length) return;

    dayTasks[index] = trimmed;
    updatedTasks[day] = dayTasks;

    emit(state.copyWith(tasksByDate: updatedTasks));
  }

  void deleteTaskAt({
    required DateTime date,
    required int index,
  }) {
    final day = HomeState.normalizeDate(date);
    final updatedTasks = Map<DateTime, List<String>>.from(state.tasksByDate);
    final updatedCompleted =
        Map<DateTime, Set<int>>.from(state.completedByDate);

    final dayTasks = List<String>.from(updatedTasks[day] ?? const []);
    if (index < 0 || index >= dayTasks.length) return;

    dayTasks.removeAt(index);
    updatedTasks[day] = dayTasks;

    final oldCompleted = updatedCompleted[day] ?? const <int>{};
    final newCompleted = <int>{};
    for (final i in oldCompleted) {
      if (i < index) newCompleted.add(i);
      if (i > index) newCompleted.add(i - 1);
    }
    updatedCompleted[day] = newCompleted;

    emit(
      state.copyWith(
        tasksByDate: updatedTasks,
        completedByDate: updatedCompleted,
      ),
    );
  }
}