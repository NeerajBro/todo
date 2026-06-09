import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/constants/app_constants.dart';
import 'package:taskflow/core/router/app_router.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:taskflow/services/notification_service.dart';
import 'package:taskflow/services/voice_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabase.instance.init();
  await NotificationService.instance.init();
  await VoiceService.instance.initSpeech();
  runApp(const ProviderScope(child: TaskFlowApp()));
}

class TaskFlowApp extends ConsumerStatefulWidget {
  const TaskFlowApp({super.key});

  @override
  ConsumerState<TaskFlowApp> createState() => _TaskFlowAppState();
}

class _TaskFlowAppState extends ConsumerState<TaskFlowApp> {
  @override
  void initState() {
    super.initState();
    FlutterOverlayWindow.overlayListener.listen((data) {
      if (data is! Map) return;
      final action = data['action'] as String?;
      if (action == null || !mounted) return;
      switch (action) {
        case 'quick_add':
        case 'add_task':
          appRouter.push('/task/new');
        case 'voice_task':
          appRouter.push('/voice');
        case 'today_tasks':
          appRouter.go('/tasks');
        case 'pending_tasks':
          appRouter.go('/tasks');
        case 'quick_note':
          appRouter.push('/note/new');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    ref.listen(tasksProvider, (_, _) {
      ref.read(homeWidgetServiceProvider).updateWidgets();
    });

    final textScale = settings.largeText ? 1.2 : 1.0;

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(accent: settings.accentColor),
      darkTheme: AppTheme.dark(accent: settings.accentColor),
      themeMode: AppTheme.toFlutterThemeMode(settings.themeMode),
      routerConfig: appRouter,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
