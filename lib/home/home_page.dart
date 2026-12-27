import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/add/add_page.dart';
import '/details/details_page.dart';
import '/home/home_cubit.dart';
import '/home/home_setting.dart';
import '/home/home_state.dart';
import '/database/todo.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
  static const _months = [
    'янв', 'фев', 'мар', 'апр', 'май', 'июн',
    'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
  ];

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final cubit = context.read<HomeCubit>();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) cubit.selectDate(picked);
  }

  Future<void> _openAddPage(BuildContext context) async {
    final cubit = context.read<HomeCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const AddPage(),
        ),
      ),
    );
  }

  Future<void> _openDetailsPage(
  BuildContext context, {
  required Todo todo,
}) async {
  final cubit = context.read<HomeCubit>();
  final changed = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: TodoDetailsPage(todo: todo),
      ),
    ),
  );

  if (changed == true && context.mounted) {
    
    cubit.selectDate(cubit.state.selectedDate);
  }
}

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final tasks = state.currentTasks;
        final completed = state.currentCompleted;
        final isDark = state.isDarkTheme;
        final bgColor = isDark ? const Color(0xFF121212) : Colors.grey.shade50;
        final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black87;

        final today = HomeState.normalizeDate(DateTime.now());
        final days = List.generate(14, (i) => today.add(Duration(days: i - 3)));

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: bgColor,
            foregroundColor: textColor,
            elevation: 0,
            title: const Text(
              'Мои задачи',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: () => _pickDate(context, state.selectedDate),
                icon: const Icon(Icons.calendar_month_outlined),
              ),
              IconButton(
                onPressed: () {
                  final cubit = context.read<HomeCubit>();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: const SettingsPage(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final day = days[index];
                      final selected = day == state.selectedDate;
                      final hasTasks =
                          (state.tasksByDate[day]?.isNotEmpty ?? false);

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => context.read<HomeCubit>().selectDate(day),
                        child: Container(
                          width: 58,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? Colors.blue : cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? Colors.blue
                                  : Colors.grey.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _weekdays[day.weekday - 1],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: selected
                                      ? Colors.white70
                                      : textColor.withValues(alpha: 0.65),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${day.day}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: selected ? Colors.white : textColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: hasTasks
                                      ? (selected ? Colors.white : Colors.blue)
                                      : Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Дата: ${state.selectedDate.day} ${_months[state.selectedDate.month - 1]} ${state.selectedDate.year}',
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Прогресс',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: tasks.isEmpty ? 0 : completed.length / tasks.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.blue,
                  backgroundColor: Colors.grey.shade300,
                ),
                const SizedBox(height: 22),
                Text(
                  'Список задач',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: tasks.isEmpty
                      ? Center(
                          child: Text(
                            'На сегодня нет задач',
                            style: TextStyle(fontSize: 16, color: textColor),
                          ),
                        )
                      : ListView.builder(
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final isDone = completed.contains(index);
                            return Card(
                              color: cardColor,
                              child: CheckboxListTile(
                                value: isDone,
                                activeColor: Colors.blue,
                                title: InkWell(
                                  onTap: () => _openDetailsPage(
                                    context,
                                    todo: Todo(
                                      id: index, 
                                      title: tasks[index], 
                                      isDone: isDone, 
                                      deadline: state.selectedDate.toIso8601String().split('T').first, 
                                      createdAt:''),
                                    
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Text(
                                      tasks[index],
                                      style: TextStyle(
                                        color: textColor,
                                        decoration: isDone
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                ),
                                onChanged: (value) => context
                                    .read<HomeCubit>()
                                    .toggleTaskCompleted(index, value),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openAddPage(context),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}