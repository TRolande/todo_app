import 'package:flutter/material.dart';

import '../services/todo_service.dart';

class TodoScreens extends StatefulWidget {
  const TodoScreens({super.key});

  @override
  State<TodoScreens> createState() => _TodoScreensState();
}

class _TodoScreensState extends State<TodoScreens> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showEditDialog({required String id, required String currentTask}) {
    final TextEditingController editController =
        TextEditingController(text: currentTask);

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Todo'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(labelText: 'Task'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newTask = editController.text.trim();
                if (newTask.isEmpty) return;
                await TodoService.updateTodo(id, newTask);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firestore Todo App'),
        actions: [
          IconButton(
            tooltip: 'Delete completed',
            onPressed: () => TodoService.deleteCompletedTodos(),
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Task',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) async {
                      final task = _controller.text.trim();
                      if (task.isEmpty) return;
                      await TodoService.addTodo(task);
                      _controller.clear();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () async {
                    final task = _controller.text.trim();
                    if (task.isEmpty) return;
                    await TodoService.addTodo(task);
                    _controller.clear();
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: TodoService.getTodosStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final querySnapshot = snapshot.data;
                final docs = querySnapshot?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(child: Text('No todos yet.'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final id = doc.id;
                    final data = doc.data() as Map<String, dynamic>;
                    final task = (data['task'] ?? '') as String;
                    final completed = (data['completed'] ?? false) as bool;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: Checkbox(
                          value: completed,
                          onChanged: (value) async {
                            final next = value ?? false;
                            await TodoService.toggleTodo(id, completed);
                          },
                        ),
                        title: GestureDetector(
                          onTap: () => _showEditDialog(
                            id: id,
                            currentTask: task,
                          ),
                          child: Text(
                            task,
                            style: TextStyle(
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: completed
                                  ? Theme.of(context).colorScheme.onSurface
                                      .withOpacity(0.5)
                                  : null,
                            ),
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await TodoService.deleteTodo(id);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


