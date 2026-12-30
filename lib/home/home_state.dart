
import 'package:todolist_flut/database/todo.dart';

class HomeState {
  final Map<DateTime, List<Todo>> tasksByDate;
  final Map<DateTime, Set<int>> completedByDate;
  final DateTime selectedDate;
  final bool isDarkTheme;

  const HomeState({
    required this.tasksByDate,
    required this.completedByDate,
    required this.selectedDate,
    required this.isDarkTheme,
  });

  static DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  List<Todo> get currentTasks =>
      tasksByDate[normalizeDate(selectedDate)] ?? const [];

  Set<int> get currentCompleted =>
      completedByDate[normalizeDate(selectedDate)] ?? const {};

  HomeState copyWith({
    Map<DateTime, List<Todo>>? tasksByDate,
    Map<DateTime, Set<int>>? completedByDate,
    DateTime? selectedDate,
    bool? isDarkTheme,
  }) {
    return HomeState(
      tasksByDate: tasksByDate ?? this.tasksByDate,
      completedByDate: completedByDate ?? this.completedByDate,
      selectedDate: selectedDate ?? this.selectedDate,
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
    );
  }
}
