import 'package:taskflow/core/enums/task_enums.dart';

class TaskModel {
  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.notes = '',
    this.categoryId,
    this.tags = const [],
    this.dueDate,
    this.dueTime,
    this.reminderDate,
    this.reminderTime,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.colorLabel,
    this.voiceNotePath,
    this.repeatType = RepeatType.none,
    this.customRepeatDays,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.completedAt,
    this.isDraft = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final String description;
  final String notes;
  final String? categoryId;
  final List<String> tags;
  final DateTime? dueDate;
  final String? dueTime;
  final DateTime? reminderDate;
  final String? reminderTime;
  final TaskPriority priority;
  final TaskStatus status;
  final int? colorLabel;
  final String? voiceNotePath;
  final RepeatType repeatType;
  final List<int>? customRepeatDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final bool isDraft;

  bool get isOverdue {
    if (status == TaskStatus.completed || status == TaskStatus.archived) {
      return false;
    }
    if (dueDate == null) return false;
    final now = DateTime.now();
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final today = DateTime(now.year, now.month, now.day);
    return due.isBefore(today);
  }

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? notes,
    String? categoryId,
    List<String>? tags,
    DateTime? dueDate,
    String? dueTime,
    DateTime? reminderDate,
    String? reminderTime,
    TaskPriority? priority,
    TaskStatus? status,
    int? colorLabel,
    String? voiceNotePath,
    RepeatType? repeatType,
    List<int>? customRepeatDays,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool? isDraft,
    bool clearDueDate = false,
    bool clearReminderDate = false,
    bool clearCategoryId = false,
    bool clearVoiceNote = false,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      tags: tags ?? this.tags,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      dueTime: dueTime ?? this.dueTime,
      reminderDate:
          clearReminderDate ? null : (reminderDate ?? this.reminderDate),
      reminderTime: reminderTime ?? this.reminderTime,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      colorLabel: colorLabel ?? this.colorLabel,
      voiceNotePath:
          clearVoiceNote ? null : (voiceNotePath ?? this.voiceNotePath),
      repeatType: repeatType ?? this.repeatType,
      customRepeatDays: customRepeatDays ?? this.customRepeatDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      completedAt: completedAt ?? this.completedAt,
      isDraft: isDraft ?? this.isDraft,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'notes': notes,
        'categoryId': categoryId,
        'tags': tags,
        'dueDate': dueDate?.toIso8601String(),
        'dueTime': dueTime,
        'reminderDate': reminderDate?.toIso8601String(),
        'reminderTime': reminderTime,
        'priority': priority.index,
        'status': status.index,
        'colorLabel': colorLabel,
        'voiceNotePath': voiceNotePath,
        'repeatType': repeatType.index,
        'customRepeatDays': customRepeatDays,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'isDraft': isDraft,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        categoryId: json['categoryId'] as String?,
        tags: List<String>.from(json['tags'] as List? ?? []),
        dueDate: json['dueDate'] != null
            ? DateTime.parse(json['dueDate'] as String)
            : null,
        dueTime: json['dueTime'] as String?,
        reminderDate: json['reminderDate'] != null
            ? DateTime.parse(json['reminderDate'] as String)
            : null,
        reminderTime: json['reminderTime'] as String?,
        priority: TaskPriority.values[json['priority'] as int? ?? 1],
        status: TaskStatus.values[json['status'] as int? ?? 0],
        colorLabel: json['colorLabel'] as int?,
        voiceNotePath: json['voiceNotePath'] as String?,
        repeatType: RepeatType.values[json['repeatType'] as int? ?? 0],
        customRepeatDays: json['customRepeatDays'] != null
            ? List<int>.from(json['customRepeatDays'] as List)
            : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
        isDraft: json['isDraft'] as bool? ?? false,
      );
}
