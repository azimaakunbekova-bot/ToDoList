import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/home/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit()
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
}