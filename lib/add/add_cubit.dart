import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/add/add_state.dart';

class AddCubit extends Cubit<AddState> {
  AddCubit() : super(const AddState());

  void changeTaskName (String name){
    emit(state.copyWith(taskName: name));
  }

  String get taskName => state.taskName;

  void addTodo(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      emit(
        state.copyWith(
          status: AddStatus.empty,
          message: 'Введите название задачи',
          version: state.version + 1,
        ),
      );
    } else if (trimmed.length < 3) {
      emit(
        state.copyWith(
          status: AddStatus.notEnoughSymbols,
          message: 'Название слишком короткое!',
          version: state.version + 1,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: AddStatus.success,
          message: 'Задача успешно сохранена!',
          version: state.version + 1,
        ),
      );
    }
  }
}