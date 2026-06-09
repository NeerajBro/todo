import 'package:taskflow/core/enums/task_enums.dart';

class AppSettings {
  AppSettings({
    this.themeMode = AppThemeMode.system,
    this.accentColor = 0xFF6366F1,
    this.fontFamily = 'Inter',
    this.taskCardStyle = 'rounded',
    this.floatingWidgetEnabled = false,
    this.lockMethod = LockMethod.none,
    this.autoLockDuration = AutoLockDuration.fiveMinutes,
    this.pinHash,
    this.speechLanguage = 'en_US',
    this.dailyTaskGoal = 5,
    this.notificationsEnabled = true,
    this.vibrationEnabled = true,
    this.customAlarmTone,
    this.largeText = false,
    this.highContrast = false,
  });

  final AppThemeMode themeMode;
  final int accentColor;
  final String fontFamily;
  final String taskCardStyle;
  final bool floatingWidgetEnabled;
  final LockMethod lockMethod;
  final AutoLockDuration autoLockDuration;
  final String? pinHash;
  final String speechLanguage;
  final int dailyTaskGoal;
  final bool notificationsEnabled;
  final bool vibrationEnabled;
  final String? customAlarmTone;
  final bool largeText;
  final bool highContrast;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? accentColor,
    String? fontFamily,
    String? taskCardStyle,
    bool? floatingWidgetEnabled,
    LockMethod? lockMethod,
    AutoLockDuration? autoLockDuration,
    String? pinHash,
    String? speechLanguage,
    int? dailyTaskGoal,
    bool? notificationsEnabled,
    bool? vibrationEnabled,
    String? customAlarmTone,
    bool? largeText,
    bool? highContrast,
    bool clearPin = false,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      fontFamily: fontFamily ?? this.fontFamily,
      taskCardStyle: taskCardStyle ?? this.taskCardStyle,
      floatingWidgetEnabled:
          floatingWidgetEnabled ?? this.floatingWidgetEnabled,
      lockMethod: lockMethod ?? this.lockMethod,
      autoLockDuration: autoLockDuration ?? this.autoLockDuration,
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      speechLanguage: speechLanguage ?? this.speechLanguage,
      dailyTaskGoal: dailyTaskGoal ?? this.dailyTaskGoal,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      customAlarmTone: customAlarmTone ?? this.customAlarmTone,
      largeText: largeText ?? this.largeText,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.index,
        'accentColor': accentColor,
        'fontFamily': fontFamily,
        'taskCardStyle': taskCardStyle,
        'floatingWidgetEnabled': floatingWidgetEnabled,
        'lockMethod': lockMethod.index,
        'autoLockDuration': autoLockDuration.index,
        'pinHash': pinHash,
        'speechLanguage': speechLanguage,
        'dailyTaskGoal': dailyTaskGoal,
        'notificationsEnabled': notificationsEnabled,
        'vibrationEnabled': vibrationEnabled,
        'customAlarmTone': customAlarmTone,
        'largeText': largeText,
        'highContrast': highContrast,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: AppThemeMode.values[json['themeMode'] as int? ?? 2],
        accentColor: json['accentColor'] as int? ?? 0xFF6366F1,
        fontFamily: json['fontFamily'] as String? ?? 'Inter',
        taskCardStyle: json['taskCardStyle'] as String? ?? 'rounded',
        floatingWidgetEnabled: json['floatingWidgetEnabled'] as bool? ?? false,
        lockMethod: LockMethod.values[json['lockMethod'] as int? ?? 0],
        autoLockDuration:
            AutoLockDuration.values[json['autoLockDuration'] as int? ?? 2],
        pinHash: json['pinHash'] as String?,
        speechLanguage: json['speechLanguage'] as String? ?? 'en_US',
        dailyTaskGoal: json['dailyTaskGoal'] as int? ?? 5,
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
        customAlarmTone: json['customAlarmTone'] as String?,
        largeText: json['largeText'] as bool? ?? false,
        highContrast: json['highContrast'] as bool? ?? false,
      );
}

class ProductivityStats {
  ProductivityStats({
    this.currentDailyStreak = 0,
    this.longestDailyStreak = 0,
    this.currentWeeklyStreak = 0,
    this.longestWeeklyStreak = 0,
    this.currentMonthlyStreak = 0,
    this.longestMonthlyStreak = 0,
    this.lastCompletionDate,
    this.missedGoals = 0,
  });

  final int currentDailyStreak;
  final int longestDailyStreak;
  final int currentWeeklyStreak;
  final int longestWeeklyStreak;
  final int currentMonthlyStreak;
  final int longestMonthlyStreak;
  final DateTime? lastCompletionDate;
  final int missedGoals;

  Map<String, dynamic> toJson() => {
        'currentDailyStreak': currentDailyStreak,
        'longestDailyStreak': longestDailyStreak,
        'currentWeeklyStreak': currentWeeklyStreak,
        'longestWeeklyStreak': longestWeeklyStreak,
        'currentMonthlyStreak': currentMonthlyStreak,
        'longestMonthlyStreak': longestMonthlyStreak,
        'lastCompletionDate': lastCompletionDate?.toIso8601String(),
        'missedGoals': missedGoals,
      };

  factory ProductivityStats.fromJson(Map<String, dynamic> json) =>
      ProductivityStats(
        currentDailyStreak: json['currentDailyStreak'] as int? ?? 0,
        longestDailyStreak: json['longestDailyStreak'] as int? ?? 0,
        currentWeeklyStreak: json['currentWeeklyStreak'] as int? ?? 0,
        longestWeeklyStreak: json['longestWeeklyStreak'] as int? ?? 0,
        currentMonthlyStreak: json['currentMonthlyStreak'] as int? ?? 0,
        longestMonthlyStreak: json['longestMonthlyStreak'] as int? ?? 0,
        lastCompletionDate: json['lastCompletionDate'] != null
            ? DateTime.parse(json['lastCompletionDate'] as String)
            : null,
        missedGoals: json['missedGoals'] as int? ?? 0,
      );

  ProductivityStats copyWith({
    int? currentDailyStreak,
    int? longestDailyStreak,
    int? currentWeeklyStreak,
    int? longestWeeklyStreak,
    int? currentMonthlyStreak,
    int? longestMonthlyStreak,
    DateTime? lastCompletionDate,
    int? missedGoals,
  }) {
    return ProductivityStats(
      currentDailyStreak: currentDailyStreak ?? this.currentDailyStreak,
      longestDailyStreak: longestDailyStreak ?? this.longestDailyStreak,
      currentWeeklyStreak: currentWeeklyStreak ?? this.currentWeeklyStreak,
      longestWeeklyStreak: longestWeeklyStreak ?? this.longestWeeklyStreak,
      currentMonthlyStreak: currentMonthlyStreak ?? this.currentMonthlyStreak,
      longestMonthlyStreak: longestMonthlyStreak ?? this.longestMonthlyStreak,
      lastCompletionDate: lastCompletionDate ?? this.lastCompletionDate,
      missedGoals: missedGoals ?? this.missedGoals,
    );
  }
}
