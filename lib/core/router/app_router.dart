import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/features/archived/archived_screen.dart';
import 'package:taskflow/features/backup/backup_screen.dart';
import 'package:taskflow/features/calendar/calendar_screen.dart';
import 'package:taskflow/features/categories/categories_screen.dart';
import 'package:taskflow/features/dashboard/dashboard_screen.dart';
import 'package:taskflow/features/notes/note_editor_screen.dart';
import 'package:taskflow/features/notes/notes_screen.dart';
import 'package:taskflow/features/search/search_screen.dart';
import 'package:taskflow/features/settings/settings_screen.dart';
import 'package:taskflow/features/shell/main_shell.dart';
import 'package:taskflow/features/splash/splash_screen.dart';
import 'package:taskflow/features/statistics/statistics_screen.dart';
import 'package:taskflow/features/tasks/task_form_screen.dart';
import 'package:taskflow/features/tasks/tasks_screen.dart';
import 'package:taskflow/features/voice/voice_task_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    ShellRoute(
      navigatorKey: shellNavigatorKey,
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/tasks',
          builder: (context, state) => const TasksScreen(),
        ),
        GoRoute(
          path: '/calendar',
          builder: (context, state) => const CalendarScreen(),
        ),
        GoRoute(
          path: '/notes',
          builder: (context, state) => const NotesScreen(),
        ),
        GoRoute(
          path: '/statistics',
          builder: (context, state) => const StatisticsScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/task/new',
      builder: (context, state) => const TaskFormScreen(),
    ),
    GoRoute(
      path: '/task/:id',
      builder: (context, state) =>
          TaskFormScreen(taskId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoriesScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/backup',
      builder: (context, state) => const BackupScreen(),
    ),
    GoRoute(
      path: '/voice',
      builder: (context, state) => const VoiceTaskScreen(),
    ),
    GoRoute(
      path: '/archived',
      builder: (context, state) => const ArchivedScreen(),
    ),
    GoRoute(
      path: '/note/new',
      builder: (context, state) => const NoteEditorScreen(),
    ),
    GoRoute(
      path: '/note/:id',
      builder: (context, state) =>
          NoteEditorScreen(noteId: state.pathParameters['id']),
    ),
  ],
);
