import 'package:flutter/material.dart';
import '../add/add_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> tasks = [];
  Set<int> completedTasks = {};

  Future<void> addTask() async {
    final newTask = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddPage(),
      ),
    );

    if (newTask != null && newTask.trim().isNotEmpty) {
      setState(() {
        completedTasks = completedTasks
            .map((index) => index + 1)
            .toSet();

        tasks.insert(0, newTask.trim());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Мои задачи',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Прогресс',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            LinearProgressIndicator(
              value: tasks.isEmpty
                  ? 0
                  : completedTasks.length / tasks.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
              color: Colors.blue,
              backgroundColor: Colors.grey.shade300,
            ),

            const SizedBox(height: 25),

            const Text(
              'Список задач',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                      child: Text(
                        'Пока задач нет',
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        return Card(
                          color: Colors.white,
                          child: CheckboxListTile(
                            value: completedTasks.contains(index),
                            activeColor: Colors.blue,
                            title: Text(
                              tasks[index],
                              style: TextStyle(
                                decoration:
                                    completedTasks.contains(index)
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  completedTasks.add(index);
                                } else {
                                  completedTasks.remove(index);
                                }
                              });
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addTask,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}