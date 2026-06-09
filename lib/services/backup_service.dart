import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/data/models/app_settings.dart';
import 'package:taskflow/data/models/category_model.dart';
import 'package:taskflow/data/models/note_model.dart';
import 'package:taskflow/data/models/tag_model.dart';
import 'package:taskflow/data/models/task_model.dart';

class BackupService {
  BackupService(this._db);

  final LocalDatabase _db;

  Map<String, dynamic> exportAll() {
    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'tasks': _db.getAllTasks().map((t) => t.toJson()).toList(),
      'categories': _db.getAllCategories().map((c) => c.toJson()).toList(),
      'tags': _db.getAllTags().map((t) => t.toJson()).toList(),
      'notes': _db.getAllNotes().map((n) => n.toJson()).toList(),
      'settings': _db.getSettings().toJson(),
      'productivityStats': _db.getProductivityStats().toJson(),
    };
  }

  Future<String> exportJsonToFile() async {
    final data = exportAll();
    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/taskflow_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    await File(path).writeAsString(
      const JsonEncoder.withIndent('  ').convert(data),
    );
    return path;
  }

  Future<void> shareJsonBackup() async {
    final path = await exportJsonToFile();
    await Share.shareXFiles([XFile(path)], text: 'TaskFlow Backup');
  }

  Future<String> exportCsvToFile() async {
    final tasks = _db.getAllTasks();
    final rows = [
      [
        'id',
        'title',
        'description',
        'status',
        'priority',
        'dueDate',
        'dueTime',
        'categoryId',
        'tags',
        'createdAt',
        'completedAt',
      ],
      ...tasks.map((t) => [
            t.id,
            t.title,
            t.description,
            t.status.name,
            t.priority.name,
            t.dueDate?.toIso8601String() ?? '',
            t.dueTime ?? '',
            t.categoryId ?? '',
            t.tags.join(';'),
            t.createdAt.toIso8601String(),
            t.completedAt?.toIso8601String() ?? '',
          ]),
    ];
    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/taskflow_tasks_${DateTime.now().millisecondsSinceEpoch}.csv';
    await File(path).writeAsString(csv);
    return path;
  }

  Future<bool> importFromFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    final content = await File(result.files.single.path!).readAsString();
    final data = jsonDecode(content) as Map<String, dynamic>;
    await importData(data);
    return true;
  }

  Future<void> importData(Map<String, dynamic> data) async {
    await _db.clearAll();

    for (final json in data['categories'] as List? ?? []) {
      await _db.saveCategory(
        CategoryModel.fromJson(Map<String, dynamic>.from(json as Map)),
      );
    }
    for (final json in data['tags'] as List? ?? []) {
      await _db.saveTag(
        TagModel.fromJson(Map<String, dynamic>.from(json as Map)),
      );
    }
    for (final json in data['tasks'] as List? ?? []) {
      await _db.saveTask(
        TaskModel.fromJson(Map<String, dynamic>.from(json as Map)),
      );
    }
    for (final json in data['notes'] as List? ?? []) {
      await _db.saveNote(
        NoteModel.fromJson(Map<String, dynamic>.from(json as Map)),
      );
    }
    if (data['settings'] != null) {
      await _db.saveSettings(
        AppSettings.fromJson(Map<String, dynamic>.from(data['settings'] as Map)),
      );
    }
    if (data['productivityStats'] != null) {
      await _db.saveProductivityStats(
        ProductivityStats.fromJson(
          Map<String, dynamic>.from(data['productivityStats'] as Map),
        ),
      );
    }
  }

  Future<void> restoreBackup(String path) async {
    final content = await File(path).readAsString();
    await importData(jsonDecode(content) as Map<String, dynamic>);
  }
}
