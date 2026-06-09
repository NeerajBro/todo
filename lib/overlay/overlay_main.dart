import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _OverlayApp());
}

class _OverlayApp extends StatefulWidget {
  const _OverlayApp();

  @override
  State<_OverlayApp> createState() => _OverlayAppState();
}

class _OverlayAppState extends State<_OverlayApp> {
  bool _expanded = false;
  int _tapCount = 0;
  DateTime? _lastTap;

  void _onTap() {
    final now = DateTime.now();
    if (_lastTap != null && now.difference(_lastTap!) < const Duration(milliseconds: 300)) {
      _tapCount++;
    } else {
      _tapCount = 1;
    }
    _lastTap = now;

    if (_tapCount >= 2) {
      _tapCount = 0;
      FlutterOverlayWindow.shareData({'action': 'today_tasks'});
      return;
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_tapCount == 1) {
        FlutterOverlayWindow.shareData({'action': 'quick_add'});
        _tapCount = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned(
            right: 16,
            bottom: 120,
            child: GestureDetector(
              onTap: _onTap,
              onLongPress: () => setState(() => _expanded = !_expanded),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: _expanded ? 200 : 56,
                height: _expanded ? 280 : 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1),
                  borderRadius: BorderRadius.circular(_expanded ? 16 : 28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _expanded
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _MenuButton(
                            icon: Icons.add_task,
                            label: 'Add Task',
                            onTap: () => FlutterOverlayWindow.shareData(
                              {'action': 'add_task'},
                            ),
                          ),
                          _MenuButton(
                            icon: Icons.mic,
                            label: 'Voice',
                            onTap: () => FlutterOverlayWindow.shareData(
                              {'action': 'voice_task'},
                            ),
                          ),
                          _MenuButton(
                            icon: Icons.today,
                            label: 'Today',
                            onTap: () => FlutterOverlayWindow.shareData(
                              {'action': 'today_tasks'},
                            ),
                          ),
                          _MenuButton(
                            icon: Icons.pending_actions,
                            label: 'Pending',
                            onTap: () => FlutterOverlayWindow.shareData(
                              {'action': 'pending_tasks'},
                            ),
                          ),
                          _MenuButton(
                            icon: Icons.note_add,
                            label: 'Quick Note',
                            onTap: () => FlutterOverlayWindow.shareData(
                              {'action': 'quick_note'},
                            ),
                          ),
                        ],
                      )
                    : const Icon(Icons.task_alt, color: Colors.white, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
