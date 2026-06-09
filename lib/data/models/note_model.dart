import 'package:taskflow/core/enums/task_enums.dart';

class ChecklistItem {
  ChecklistItem({required this.text, this.isChecked = false});

  final String text;
  final bool isChecked;

  ChecklistItem copyWith({String? text, bool? isChecked}) => ChecklistItem(
        text: text ?? this.text,
        isChecked: isChecked ?? this.isChecked,
      );

  Map<String, dynamic> toJson() => {'text': text, 'isChecked': isChecked};

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        text: json['text'] as String,
        isChecked: json['isChecked'] as bool? ?? false,
      );
}

class NoteModel {
  NoteModel({
    required this.id,
    required this.title,
    this.content = '',
    this.type = NoteType.richText,
    this.checklistItems = const [],
    this.voiceNotePath,
    this.isPinned = false,
    this.isArchived = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final String content;
  final NoteType type;
  final List<ChecklistItem> checklistItems;
  final String? voiceNotePath;
  final bool isPinned;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    NoteType? type,
    List<ChecklistItem>? checklistItems,
    String? voiceNotePath,
    bool? isPinned,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearVoiceNote = false,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      checklistItems: checklistItems ?? this.checklistItems,
      voiceNotePath:
          clearVoiceNote ? null : (voiceNotePath ?? this.voiceNotePath),
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'type': type.index,
        'checklistItems': checklistItems.map((e) => e.toJson()).toList(),
        'voiceNotePath': voiceNotePath,
        'isPinned': isPinned,
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String? ?? '',
        type: NoteType.values[json['type'] as int? ?? 0],
        checklistItems: (json['checklistItems'] as List? ?? [])
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        voiceNotePath: json['voiceNotePath'] as String?,
        isPinned: json['isPinned'] as bool? ?? false,
        isArchived: json['isArchived'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
