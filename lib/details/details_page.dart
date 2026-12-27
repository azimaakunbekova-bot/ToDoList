import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/database/database.dart';
import 'package:todolist_flut/database/todo.dart';
import 'package:todolist_flut/home/home_cubit.dart';
import 'details_cubit.dart';
import 'details_state.dart';

class TodoDetailsPage extends StatefulWidget {
  final Todo todo;

  const TodoDetailsPage({super.key, required this.todo});

  @override
  State<TodoDetailsPage> createState() => _TodoDetailsPageState();
}

class _TodoDetailsPageState extends State<TodoDetailsPage> {
  late final TextEditingController _titleController;
  late String _deadline;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo.title);
    _deadline = widget.todo.deadline;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final parsed = DateTime.tryParse(_deadline) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        final mm = picked.month.toString().padLeft(2, '0');
        final dd = picked.day.toString().padLeft(2, '0');
        _deadline = '${picked.year}-$mm-$dd';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();
    AppDatabase? db = homeCubit.database;

    return BlocProvider(
      create: (_) => TodoDetailsCubit(db),
      child: BlocConsumer<TodoDetailsCubit, TodoDetailsState>(
        listener: (context, state) {
          if (state.status == TodoDetailsStatus.success) {
            final day = DateTime.tryParse(_deadline) ?? DateTime.now();
            if (state.isDeleted) {
              homeCubit.deleteTaskAt(date: day, index: widget.todo.id);
            } else {
              homeCubit.updateTaskAt(
                date: day,
                index: widget.todo.id,
                newTitle: _titleController.text,
              );
            }
            Navigator.of(context).pop(true);
          } else if (state.status == TodoDetailsStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.status == TodoDetailsStatus.loading;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Редактировать задачу'),
              actions: [
                IconButton(
                  tooltip: 'Удалить',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: isLoading
                      ? null
                      : () => context
                          .read<TodoDetailsCubit>()
                          .deleteTodo(widget.todo),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Название задачи'),
                  const SizedBox(height: 8),
                  TextField(controller: _titleController),
                  const SizedBox(height: 20),
                  const Text('Дата выполнения'),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: Text(_deadline),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: isLoading ? null : _pickDate,
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => context.read<TodoDetailsCubit>().updateTodo(
                              todo: widget.todo,
                              title: _titleController.text,
                              deadline: _deadline,
                            ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Сохранить изменения'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}