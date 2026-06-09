enum TaskPriority { low, medium, high, critical }

enum TaskStatus { pending, inProgress, completed, archived }

enum RepeatType { none, daily, weekly, monthly, yearly, custom }

enum NoteType { richText, checklist, voice }

enum AppThemeMode { light, dark, system }

enum LockMethod { none, pin, biometric }

enum AutoLockDuration { immediately, oneMinute, fiveMinutes }

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.critical:
        return 'Critical';
    }
  }

  int get sortOrder => index;
}

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.archived:
        return 'Archived';
    }
  }
}

extension RepeatTypeX on RepeatType {
  String get label {
    switch (this) {
      case RepeatType.none:
        return 'One-Time';
      case RepeatType.daily:
        return 'Daily';
      case RepeatType.weekly:
        return 'Weekly';
      case RepeatType.monthly:
        return 'Monthly';
      case RepeatType.yearly:
        return 'Yearly';
      case RepeatType.custom:
        return 'Custom';
    }
  }
}
