import 'dart:io';
import 'dart:convert';
import 'task.dart';
import 'exceptions.dart';

// Handles task persistence to file system
class TaskStorage {
  final String filePath;
  
  TaskStorage(this.filePath);

  // Save with proper exception handling
  Future<void> saveTasksOrThrow(List<Task> tasks) async {
    try {
      final file = File(filePath);
      final jsonList = tasks.map((task) => {
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'dueDate': task.dueDate?.toIso8601String(),
        'isCompleted': task.isCompleted,
      }).toList();
      
      final jsonString = JsonEncoder.withIndent('  ').convert(jsonList);
      await file.writeAsString(jsonString);
      print('Saved ${tasks.length} tasks successfully');
    } on FileSystemException catch (e) {
      throw StorageException('save', e.message);
    } on JsonUnsupportedObjectError catch (e) {
      throw StorageException('save', 'Invalid JSON: ${e.unsupportedObject}');
    } catch (e) {
      throw StorageException('save', e.toString());
    }
  }
  
  // Load with proper exception handling
  Future<List<Task>> loadTasksOrThrow() async {
    try {
      final file = File(filePath);
      
      if (!await file.exists()) {
        return []; // Empty list is valid, not an error
      }
      
      final jsonString = await file.readAsString();
      final jsonList = jsonDecode(jsonString) as List;
      
      return jsonList.map((json) {
        try {
          return Task(
            id: json['id'] as String,
            title: json['title'] as String,
            description: json['description'] as String? ?? '',
            dueDate: json['dueDate'] != null 
                ? DateTime.parse(json['dueDate'] as String) 
                : null,
            isCompleted: json['isCompleted'] as bool? ?? false,
          );
        } catch (e) {
          throw StorageException(
            'load', 
            'Invalid task data: ${json['id'] ?? 'unknown'}'
          );
        }
      }).toList();
    } on FileSystemException catch (e) {
      throw StorageException('load', e.message);
    } on FormatException catch (e) {
      throw StorageException('load', 'Invalid JSON format: ${e.message}');
    } catch (e) {
      if (e is StorageException) rethrow;
      throw StorageException('load', e.toString());
    }
  }
  
  // Delete all saved tasks
  Future<bool> clearTasks() async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        print('Cleared all saved tasks');
        return true;
      }
      return false;
    } catch (e) {
      print('Error clearing tasks: $e');
      return false;
    }
  }
  
  // Simulate network delay for learning async
  Future<void> simulateNetworkDelay() async {
    print('Simulating network request...');
    await Future.delayed(Duration(seconds: 2));
    print('Network request completed!');
  }
}