import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/database/database.dart';
import 'package:todolist_flut/database/todo.dart';
import 'details_state.dart';
import 'not_enough.dart';

class TodoDetailsCubit extends Cubit<TodoDetailsState> {
  final AppDatabase? _database;

  TodoDetailsCubit(this._database) : super(const TodoDetailsState());


  void updateTodo({
  required Todo todo,
  required String title,
  required String deadline,
}) {
  emit(
    state.copyWith(
      status: TodoDetailsStatus.loading,
      errorMessage: null,
    ),
  );

  try {
    final trimmedTitle = title.trim();

    if (trimmedTitle.length < 3) {
      throw NotEnoughSymbolsException();
    }

    final updated = Todo(
      id: todo.id,
      title: trimmedTitle,
      isDone: todo.isDone,
      deadline: deadline,
      createdAt: todo.createdAt,
    );

    _database?.updateTodo(updated);

    emit(
      state.copyWith(
        status: TodoDetailsStatus.success,
        isDeleted: false,
      ),
    );
  } on NotEnoughSymbolsException catch (e) {
    emit(
      state.copyWith(
        status: TodoDetailsStatus.failure,
        errorMessage: e.message,
      ),
    );
  } catch (e) {
    emit(
      state.copyWith(
        status: TodoDetailsStatus.failure,
        errorMessage: 'Не удалось обновить задачу',
      ),
    );
  }
}

 

  void deleteTodo(Todo todo) {
    emit(state.copyWith(status: TodoDetailsStatus.loading, errorMessage: null));
    try {
      _database?.deleteTodo(todo.id);
      emit(state.copyWith(status: TodoDetailsStatus.success, isDeleted: true));
    } catch (_) {
      emit(
        state.copyWith(
          status: TodoDetailsStatus.failure,
          errorMessage: 'Не удалось удалить задачу',
        ),
      );
    }
  }
}