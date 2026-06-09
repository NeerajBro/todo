# TaskFlow

Premium offline Flutter to-do and productivity app. No backend, no login, no cloud — everything stays on your device.

## Features

- **Task management** — priorities, statuses, due dates, reminders, repeats, tags, categories
- **Voice tasks** — create tasks by speaking (English, Hindi, Marathi, Gujarati, Tamil, Telugu)
- **Calendar** — month/week views with task markers
- **Notes** — rich text and checklist notes, convert to tasks
- **Dashboard & statistics** — productivity score, streaks, charts
- **Search & filters** — global search with priority/category filters
- **Reminders** — local notifications with snooze support
- **Floating widget** — Android overlay quick-access (chat-head style)
- **Home screen widgets** — Android widget showing today's tasks
- **Backup** — export/import JSON, export CSV
- **Security** — optional PIN or biometric app lock
- **Themes** — light, dark, system with accent colors

## Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.x (Material 3) |
| State | Riverpod |
| Database | Hive (local JSON boxes) |
| Navigation | go_router |
| Charts | fl_chart |
| Calendar | table_calendar |
| Notifications | flutter_local_notifications |
| Overlay | flutter_overlay_window |

## Project Structure

```
lib/
├── core/           # constants, enums, theme, router
├── data/           # models, repositories, local database
├── features/       # screens by feature
├── overlay/        # floating widget entry point
├── providers/      # Riverpod providers
├── services/       # notifications, voice, backup, etc.
├── widgets/        # shared UI components
└── main.dart
```

## Database Schema

Hive boxes store JSON maps:

| Box | Model | Key fields |
|-----|-------|------------|
| `tasks` | TaskModel | title, status, priority, dueDate, tags, reminder |
| `categories` | CategoryModel | name, color, icon |
| `tags` | TagModel | name |
| `notes` | NoteModel | title, content, type, checklist |
| `settings` | AppSettings | theme, lock, goals, floating widget |

## Getting Started

### Prerequisites

- Flutter SDK 3.38+ (stable channel)
- Android Studio / Xcode for device builds
- Android SDK 23+ (Android 6.0+)

### Install & Run

```bash
cd taskflow
flutter pub get
flutter run
```

### Android Release Build

```bash
flutter build apk --release
# or
flutter build appbundle --release
```

## Android Permissions

Configured in `android/app/src/main/AndroidManifest.xml`:

| Permission | Purpose |
|------------|---------|
| `POST_NOTIFICATIONS` | Task reminders |
| `SCHEDULE_EXACT_ALARM` | Precise alarm scheduling |
| `RECORD_AUDIO` | Voice tasks and voice notes |
| `SYSTEM_ALERT_WINDOW` | Floating overlay widget |
| `USE_BIOMETRIC` | App lock |
| `VIBRATE` | Alarm vibration |

Enable the floating widget under **Settings → Floating Widget**. Grant overlay permission when prompted.

## iOS Setup

1. Open `ios/Runner.xcworkspace` in Xcode
2. Add to `Info.plist`:
   - `NSMicrophoneUsageDescription` — voice features
   - `NSSpeechRecognitionUsageDescription` — speech-to-text
   - `UIBackgroundModes` — `fetch`, `processing` for notifications
3. Enable Push Notifications capability (local only)
4. Run: `flutter run -d <ios-device>`

> Floating overlay and home widgets are Android-first. iOS supports core task features.

## Floating Widget

- **Single tap** → Quick add task
- **Double tap** → Today's tasks
- **Long press** → Expand menu (add, voice, today, pending, notes)

Overlay entry: `lib/overlay/overlay_main.dart`

## Home Screen Widget

Add the **TaskFlow** widget from your Android launcher. It reads task counts from `home_widget` shared storage and updates when tasks change.

## Backup Format

JSON export includes all boxes:

```json
{
  "version": 1,
  "exportedAt": "2026-06-09T12:00:00.000Z",
  "tasks": [],
  "categories": [],
  "tags": [],
  "notes": [],
  "settings": {},
  "productivityStats": {}
}
```

## Performance

- Hive box reads are in-memory after open
- Search filters in Dart (suitable for 10,000+ tasks on modern devices)
- Lazy list rendering via `ListView.builder`

## License

Private / personal use. Not published to pub.dev.
# todo
