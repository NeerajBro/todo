import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FloatingWidgetService {
  FloatingWidgetService._();
  static final FloatingWidgetService instance = FloatingWidgetService._();

  static const _positionXKey = 'overlay_pos_x';
  static const _positionYKey = 'overlay_pos_y';

  Future<bool> isPermissionGranted() =>
      FlutterOverlayWindow.isPermissionGranted();

  Future<bool> requestPermission() async {
    final result = await FlutterOverlayWindow.requestPermission();
    return result ?? false;
  }

  Future<bool> show() async {
    if (!await isPermissionGranted()) {
      final granted = await requestPermission();
      if (!granted) return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedX = prefs.getDouble(_positionXKey);
    final savedY = prefs.getDouble(_positionYKey);

    await FlutterOverlayWindow.showOverlay(
      height: 56,
      width: 56,
      alignment: OverlayAlignment.centerRight,
      positionGravity: PositionGravity.auto,
      enableDrag: true,
      overlayTitle: 'TaskFlow',
      overlayContent: 'Quick access to tasks',
      flag: OverlayFlag.defaultFlag,
      startPosition: savedX != null && savedY != null
          ? OverlayPosition(savedX, savedY)
          : null,
    );
    return true;
  }

  Future<void> hide() => FlutterOverlayWindow.closeOverlay();

  Future<void> savePosition(double x, double y) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_positionXKey, x);
    await prefs.setDouble(_positionYKey, y);
  }

  Future<void> shareData(Map<String, String> data) async {
    await FlutterOverlayWindow.shareData(data);
  }
}
