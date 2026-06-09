import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/services/app_lock_service.dart';
import 'package:taskflow/services/floating_widget_service.dart';
import 'package:taskflow/providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Appearance'),
          ListTile(
            title: const Text('Theme'),
            subtitle: Text(settings.themeMode.name),
            trailing: DropdownButton<AppThemeMode>(
              value: settings.themeMode,
              underline: const SizedBox.shrink(),
              items: AppThemeMode.values
                  .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  ref.read(settingsProvider.notifier).update(
                        settings.copyWith(themeMode: v),
                      );
                }
              },
            ),
          ),
          ListTile(
            title: const Text('Accent Color'),
            trailing: CircleAvatar(
              backgroundColor: Color(settings.accentColor),
              radius: 16,
            ),
            onTap: () => _pickAccent(context, ref, settings),
          ),
          const _SectionHeader('Productivity'),
          ListTile(
            title: const Text('Daily Task Goal'),
            subtitle: Text('${settings.dailyTaskGoal} tasks per day'),
            trailing: SizedBox(
              width: 120,
              child: Slider(
                value: settings.dailyTaskGoal.toDouble(),
                min: 1,
                max: 20,
                divisions: 19,
                label: '${settings.dailyTaskGoal}',
                onChanged: (v) {
                  ref.read(settingsProvider.notifier).update(
                        settings.copyWith(dailyTaskGoal: v.round()),
                      );
                },
              ),
            ),
          ),
          const _SectionHeader('Floating Widget'),
          SwitchListTile(
            title: const Text('Enable Floating Widget'),
            subtitle: const Text('Quick access overlay (Android)'),
            value: settings.floatingWidgetEnabled,
            onChanged: (v) async {
              if (v) {
                final shown = await FloatingWidgetService.instance.show();
                if (!shown && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Overlay permission required'),
                    ),
                  );
                  return;
                }
              } else {
                await FloatingWidgetService.instance.hide();
              }
              ref.read(settingsProvider.notifier).update(
                    settings.copyWith(floatingWidgetEnabled: v),
                  );
            },
          ),
          const _SectionHeader('Security'),
          ListTile(
            title: const Text('App Lock'),
            subtitle: Text(settings.lockMethod.name),
            trailing: DropdownButton<LockMethod>(
              value: settings.lockMethod,
              underline: const SizedBox.shrink(),
              items: LockMethod.values
                  .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                  .toList(),
              onChanged: (v) async {
                if (v == LockMethod.pin) {
                  await _setupPin(context, ref, settings);
                } else if (v == LockMethod.biometric) {
                  final can = await AppLockService.instance.canCheckBiometrics();
                  if (!can && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Biometrics unavailable')),
                    );
                    return;
                  }
                }
                ref.read(settingsProvider.notifier).update(
                      settings.copyWith(lockMethod: v ?? LockMethod.none),
                    );
              },
            ),
          ),
          ListTile(
            title: const Text('Auto Lock'),
            subtitle: Text(settings.autoLockDuration.name),
            trailing: DropdownButton<AutoLockDuration>(
              value: settings.autoLockDuration,
              underline: const SizedBox.shrink(),
              items: AutoLockDuration.values
                  .map((d) => DropdownMenuItem(value: d, child: Text(d.name)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  ref.read(settingsProvider.notifier).update(
                        settings.copyWith(autoLockDuration: v),
                      );
                }
              },
            ),
          ),
          const _SectionHeader('Voice'),
          ListTile(
            title: const Text('Speech Language'),
            subtitle: Text(settings.speechLanguage),
            trailing: DropdownButton<String>(
              value: settings.speechLanguage,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'en_US', child: Text('English')),
                DropdownMenuItem(value: 'hi_IN', child: Text('Hindi')),
                DropdownMenuItem(value: 'mr_IN', child: Text('Marathi')),
                DropdownMenuItem(value: 'gu_IN', child: Text('Gujarati')),
                DropdownMenuItem(value: 'ta_IN', child: Text('Tamil')),
                DropdownMenuItem(value: 'te_IN', child: Text('Telugu')),
              ],
              onChanged: (v) {
                if (v != null) {
                  ref.read(settingsProvider.notifier).update(
                        settings.copyWith(speechLanguage: v),
                      );
                }
              },
            ),
          ),
          const _SectionHeader('Notifications'),
          SwitchListTile(
            title: const Text('Notifications'),
            value: settings.notificationsEnabled,
            onChanged: (v) => ref.read(settingsProvider.notifier).update(
                  settings.copyWith(notificationsEnabled: v),
                ),
          ),
          SwitchListTile(
            title: const Text('Vibration'),
            value: settings.vibrationEnabled,
            onChanged: (v) => ref.read(settingsProvider.notifier).update(
                  settings.copyWith(vibrationEnabled: v),
                ),
          ),
          const _SectionHeader('Accessibility'),
          SwitchListTile(
            title: const Text('Large Text'),
            value: settings.largeText,
            onChanged: (v) => ref.read(settingsProvider.notifier).update(
                  settings.copyWith(largeText: v),
                ),
          ),
          SwitchListTile(
            title: const Text('High Contrast'),
            value: settings.highContrast,
            onChanged: (v) => ref.read(settingsProvider.notifier).update(
                  settings.copyWith(highContrast: v),
                ),
          ),
          const _SectionHeader('Data'),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Backup & Restore'),
            onTap: () => context.push('/backup'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAccent(
    BuildContext context,
    WidgetRef ref,
    dynamic settings,
  ) async {
    const colors = [
      0xFF6366F1,
      0xFF3B82F6,
      0xFF10B981,
      0xFFF59E0B,
      0xFFEF4444,
      0xFF8B5CF6,
    ];
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accent Color'),
        content: Wrap(
          spacing: 12,
          children: colors.map((c) {
            return GestureDetector(
              onTap: () {
                ref.read(settingsProvider.notifier).update(
                      settings.copyWith(accentColor: c),
                    );
                Navigator.pop(context);
              },
              child: CircleAvatar(backgroundColor: Color(c), radius: 20),
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _setupPin(
    BuildContext context,
    WidgetRef ref,
    dynamic settings,
  ) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set PIN'),
        content: TextField(
          controller: controller,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(labelText: '4-6 digit PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Set'),
          ),
        ],
      ),
    );
    if (confirmed == true && controller.text.length >= 4) {
      final hash = AppLockService.instance.hashPin(controller.text);
      ref.read(settingsProvider.notifier).update(
            settings.copyWith(
              lockMethod: LockMethod.pin,
              pinHash: hash,
            ),
          );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
