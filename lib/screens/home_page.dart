import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../widgets/add_edit_task_dialog.dart';
import '../widgets/task_tile.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _addTask(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const AddEditTaskDialog(title: 'Add Task'),
    );
    if (text != null) {
      await context.read<TaskProvider>().addTask(text);
    }
  }

  Future<void> _editTask(
    BuildContext context,
    String id,
    String initial,
  ) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => AddEditTaskDialog(title: 'Edit Task', initial: initial),
    );
    if (text != null) {
      await context.read<TaskProvider>().editTask(id, text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TaskProvider>();

    if (!prov.isLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tasks = prov.tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do'),
        actions: [
          PopupMenuButton<TaskFilter>(
            initialValue: prov.filter,
            onSelected: prov.setFilter,
            itemBuilder: (context) => const [
              PopupMenuItem(value: TaskFilter.all, child: Text('All')),
              PopupMenuItem(value: TaskFilter.active, child: Text('Active')),
              PopupMenuItem(
                value: TaskFilter.completed,
                child: Text('Completed'),
              ),
            ],
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(
            onPressed: prov.clearCompleted,
            tooltip: 'Clear completed',
            icon: const Icon(Icons.cleaning_services),
          ),
        ],
      ),
      body: tasks.isEmpty
          ? const Center(child: Text('No tasks yet. Tap + to add one.'))
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const Divider(height: 0),
              itemBuilder: (context, i) {
                final t = tasks[i];
                return TaskTile(
                  task: t,
                  onToggle: () => prov.toggleTask(t.id),
                  onDelete: () => prov.deleteTask(t.id),
                  onEdit: () => _editTask(context, t.id, t.title),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTask(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
