import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_flut/add/add_cubit.dart';
import 'package:todolist_flut/add/add_state.dart';
import 'package:todolist_flut/home/home_cubit.dart';

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  SnackBar _buildSnackBar(String message, {required bool isSuccess}) {
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      backgroundColor:
          isSuccess ? const Color(0xFF43A047) : const Color(0xFFE53935),
      content: Row(
        children: [
          if (isSuccess)
            const Icon(Icons.check, color: Colors.white, size: 22)
          else
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              alignment: Alignment.center,
              child: const Text(
                '!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  height: 1,
                ),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onSaveTap(BuildContext pageContext) async {
    final title = _textEditingController.text.trim();
    final homeCubit = context.read<HomeCubit>();
    final messenger = ScaffoldMessenger.of(context);

    pageContext.read<AddCubit>().addTodo(title);

    if (title.length >= 3) {
      homeCubit.addTodo(title);
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      messenger.showSnackBar(
        _buildSnackBar('Задача успешно сохранена!', isSuccess: true),
      );
      Navigator.pop(context, title);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddCubit(),
      child: Builder(
        builder: (pageContext) {
          return BlocListener<AddCubit, AddState>(
            listenWhen: (prev, curr) => prev.version != curr.version,
            listener: (listenerContext, state) {
              final msg = state.message ?? '';
              if (state.status == AddStatus.empty ||
                  state.status == AddStatus.notEnoughSymbols) {
                ScaffoldMessenger.of(listenerContext)
                  ..removeCurrentSnackBar()
                  ..showSnackBar(_buildSnackBar(msg, isSuccess: false));
              }
            },
            child: Scaffold(
              appBar: AppBar(
                backgroundColor:
                    Theme.of(context).colorScheme.inversePrimary,
                title: const Text('Новая задача'),
              ),
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Название задачи',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _textEditingController,
                      decoration: InputDecoration(
                        hintText: 'Введите задачу',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => _onSaveTap(pageContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Сохранить изменения'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}