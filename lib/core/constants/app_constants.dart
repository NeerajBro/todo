class AppConstants {
  AppConstants._();

  static const String appName = 'TaskFlow';
  static const String hiveTasksBox = 'tasks';
  static const String hiveCategoriesBox = 'categories';
  static const String hiveTagsBox = 'tags';
  static const String hiveNotesBox = 'notes';
  static const String hiveSettingsBox = 'settings';
  static const String hiveGoalsBox = 'goals';

  static const List<Map<String, dynamic>> defaultCategories = [
    {'name': 'Personal', 'color': 0xFF6366F1, 'icon': 'person'},
    {'name': 'Work', 'color': 0xFF3B82F6, 'icon': 'work'},
    {'name': 'Business', 'color': 0xFF8B5CF6, 'icon': 'business'},
    {'name': 'Shopping', 'color': 0xFFEC4899, 'icon': 'shopping_cart'},
    {'name': 'Health', 'color': 0xFF10B981, 'icon': 'favorite'},
    {'name': 'Finance', 'color': 0xFFF59E0B, 'icon': 'account_balance'},
    {'name': 'Study', 'color': 0xFF14B8A6, 'icon': 'school'},
  ];

  static const List<String> supportedLanguages = [
    'en_US',
    'hi_IN',
    'mr_IN',
    'gu_IN',
    'ta_IN',
    'te_IN',
  ];
}
