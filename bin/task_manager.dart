import 'dart:io';
import '../lib/task.dart';
import '../lib/task_manager.dart';
import '../lib/storage.dart';
import '../lib/result.dart'; 

void main() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  while (true) {
    print('\n=== Task Manager CLI ===');
    print('1. Add Task');
    print('2. Edit Task');
    print('3. Search Task by Title');
    print('4. Remove Task');
    print('5. Show All Tasks');
    print('6. Save Tasks');
    print('7. Load Tasks');
    print('0. Exit');
    stdout.write('Choose option: ');
    final choice = stdin.readLineSync();

    switch (choice) {
      case '1':
        await addTask(manager);
        break;
      case '2':
        await editTask(manager);
        break;
      case '3':
        searchTask(manager);
        break;
      case '4':
        removeTask(manager);
        break;
      case '5':
        showAllTasks(manager);
        break;
      case '6':
        await saveTasks(manager, storage);
        break;
      case '7':
        await loadTasks(manager, storage);
        break;
      case '0':
        print('Goodbye!');
        return;
      default:
        print('Invalid option.');
    }
  }
}

Future<void> addTask(TaskManager manager) async {
  stdout.write('Enter Task ID: ');
  final id = stdin.readLineSync() ?? '';
  stdout.write('Enter Title: ');
  final title = stdin.readLineSync() ?? '';
  stdout.write('Enter Description: ');
  final desc = stdin.readLineSync() ?? '';
  stdout.write('Enter Due Date (YYYY-MM-DD) or leave blank: ');
  final dueInput = stdin.readLineSync();
  DateTime? dueDate;
  if (dueInput != null && dueInput.trim().isNotEmpty) {
    try {
      dueDate = DateTime.parse(dueInput.trim());
    } catch (_) {
      print('Invalid date format.');
      return;
    }
  }
  final task = Task(id: id, title: title, description: desc, dueDate: dueDate);
  final result = manager.addTaskSafe(task);
  result.onSuccess((t) => print('Task added.'));
  result.onFailure(print);
}

Future<void> editTask(TaskManager manager) async {
  stdout.write('Enter Task ID to edit: ');
  final id = stdin.readLineSync() ?? '';
  final result = manager.findTaskSafe(id);
  if (result.isFailure) {
    print('Task not found.');
    return;
  }
  final task = result.valueOrNull!;
  stdout.write('Edit Title (${task.title}): ');
  final title = stdin.readLineSync();
  if (title != null && title.trim().isNotEmpty) task.title = title;
  stdout.write('Edit Description (${task.description}): ');
  final desc = stdin.readLineSync();
  if (desc != null) task.description = desc;
  stdout.write('Edit Due Date (${task.dueDate?.toIso8601String() ?? "none"}): ');
  final dueInput = stdin.readLineSync();
  if (dueInput != null && dueInput.trim().isNotEmpty) {
    try {
      task.dueDate = DateTime.parse(dueInput.trim());
    } catch (_) {
      print('Invalid date format.');
    }
  }
  print('Task updated.');
}

void searchTask(TaskManager manager) {
  stdout.write('Enter title keyword: ');
  final keyword = stdin.readLineSync()?.toLowerCase() ?? '';
  final found = manager.allTasks.where((t) => t.title.toLowerCase().contains(keyword)).toList();
  if (found.isEmpty) {
    print('No tasks found.');
  } else {
    for (var t in found) print(t);
  }
}

void removeTask(TaskManager manager) {
  stdout.write('Enter Task ID to remove: ');
  final id = stdin.readLineSync() ?? '';
  final result = manager.removeTaskSafe(id);
  result.onSuccess(print);
  result.onFailure(print);
}

void showAllTasks(TaskManager manager) {
  if (manager.allTasks.isEmpty) {
    print('No tasks.');
    return;
  }
  for (var t in manager.allTasks) print(t);
}

Future<void> saveTasks(TaskManager manager, TaskStorage storage) async {
  try {
    await storage.saveTasksOrThrow(manager.allTasks);
    print('Tasks saved.');
  } catch (e) {
    print('Save failed: $e');
  }
}

Future<void> loadTasks(TaskManager manager, TaskStorage storage) async {
  try {
    final loaded = await storage.loadTasksOrThrow();
    manager.allTasks.forEach((t) => manager.removeTaskSafe(t.id));
    for (var t in loaded) {
      manager.addTaskSafe(t);
    }
    print('Tasks loaded.');
  } catch (e) {
    print('Load failed: $e');
  }
}