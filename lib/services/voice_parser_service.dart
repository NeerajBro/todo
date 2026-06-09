import 'package:taskflow/core/enums/task_enums.dart';

class ParsedVoiceTask {
  ParsedVoiceTask({
    required this.title,
    this.dueDate,
    this.dueTime,
    this.priority = TaskPriority.medium,
    this.categoryHint,
    this.rawText = '',
  });

  final String title;
  final DateTime? dueDate;
  final String? dueTime;
  final TaskPriority priority;
  final String? categoryHint;
  final String rawText;
}

class VoiceParserService {
  VoiceParserService._();
  static final VoiceParserService instance = VoiceParserService._();

  ParsedVoiceTask parse(String text) {
    var working = text.trim();
    var priority = TaskPriority.medium;
    String? categoryHint;
    DateTime? dueDate;
    String? dueTime;

    final lower = working.toLowerCase();

    if (lower.contains('critical') || lower.contains('urgent')) {
      priority = TaskPriority.critical;
      working = _removeKeywords(working, ['critical', 'urgent', 'priority']);
    } else if (lower.contains('high priority') || lower.contains('high')) {
      priority = TaskPriority.high;
      working = _removeKeywords(working, ['high priority', 'high']);
    } else if (lower.contains('low priority') || lower.contains('low')) {
      priority = TaskPriority.low;
      working = _removeKeywords(working, ['low priority', 'low']);
    }

    for (final cat in ['work', 'personal', 'health', 'finance', 'study', 'shopping', 'business']) {
      if (lower.contains(cat)) {
        categoryHint = cat[0].toUpperCase() + cat.substring(1);
        break;
      }
    }

    final timeMatch = RegExp(
      r'(\d{1,2})\s*(?::|)\s*(\d{2})?\s*(am|pm)?',
      caseSensitive: false,
    ).firstMatch(lower);
    if (timeMatch != null) {
      var hour = int.parse(timeMatch.group(1)!);
      final minute = int.tryParse(timeMatch.group(2) ?? '0') ?? 0;
      final ampm = timeMatch.group(3);
      if (ampm == 'pm' && hour < 12) hour += 12;
      if (ampm == 'am' && hour == 12) hour = 0;
      dueTime =
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
      working = working.replaceAll(timeMatch.group(0)!, '').trim();
    }

    final now = DateTime.now();
    if (lower.contains('tomorrow')) {
      dueDate = DateTime(now.year, now.month, now.day + 1);
      working = _removeKeywords(working, ['tomorrow']);
    } else if (lower.contains('today')) {
      dueDate = DateTime(now.year, now.month, now.day);
      working = _removeKeywords(working, ['today']);
    } else if (lower.contains('next monday')) {
      dueDate = _nextWeekday(DateTime.monday);
      working = _removeKeywords(working, ['next monday']);
    } else if (lower.contains('next tuesday')) {
      dueDate = _nextWeekday(DateTime.tuesday);
      working = _removeKeywords(working, ['next tuesday']);
    } else if (lower.contains('next wednesday')) {
      dueDate = _nextWeekday(DateTime.wednesday);
      working = _removeKeywords(working, ['next wednesday']);
    } else if (lower.contains('next thursday')) {
      dueDate = _nextWeekday(DateTime.thursday);
      working = _removeKeywords(working, ['next thursday']);
    } else if (lower.contains('next friday')) {
      dueDate = _nextWeekday(DateTime.friday);
      working = _removeKeywords(working, ['next friday']);
    }

    final dayMatch = RegExp(r'on the (\d{1,2})(?:st|nd|rd|th)?').firstMatch(lower);
    if (dayMatch != null) {
      final day = int.parse(dayMatch.group(1)!);
      var month = now.month;
      var year = now.year;
      if (day < now.day) {
        month++;
        if (month > 12) {
          month = 1;
          year++;
        }
      }
      dueDate = DateTime(year, month, day);
      working = working.replaceAll(dayMatch.group(0)!, '').trim();
    }

    working = _removeKeywords(working, [
      'at',
      'on',
      'remind me',
      'reminder',
      'please',
      'to',
    ]);

    final title = working
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .replaceAll(RegExp(r'^call\s+'), 'Call ')
        .replaceAll(RegExp(r'^pay\s+'), 'Pay ');

    return ParsedVoiceTask(
      title: title.isEmpty ? text.trim() : title,
      dueDate: dueDate,
      dueTime: dueTime,
      priority: priority,
      categoryHint: categoryHint,
      rawText: text,
    );
  }

  String _removeKeywords(String text, List<String> keywords) {
    var result = text;
    for (final kw in keywords) {
      result = result.replaceAll(RegExp(kw, caseSensitive: false), '');
    }
    return result.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  DateTime _nextWeekday(int weekday) {
    final now = DateTime.now();
    var days = (weekday - now.weekday + 7) % 7;
    if (days == 0) days = 7;
    return DateTime(now.year, now.month, now.day + days);
  }
}
