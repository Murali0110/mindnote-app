import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OverlayService {
  static Future<bool> ensurePermission() async {
    final bool granted = await FlutterOverlayWindow.isPermissionGranted();
    if (granted) return true;
    final bool? result = await FlutterOverlayWindow.requestPermission();
    return result ?? false;
  }

  static int _bubbleSize(String size) {
    if (size == 'Small') return 68;
    if (size == 'Large') return 100;
    return 84;
  }

  static Future<void> showBubble() async {
    final bool granted = await ensurePermission();
    if (!granted) return;

    final prefs = await SharedPreferences.getInstance();
    final bool show = prefs.getBool('bubble') ?? true;
    if (!show) return;

    final bool isActive = await FlutterOverlayWindow.isActive();
    if (isActive) return;

    final String size = prefs.getString('bubbleSize') ?? 'Medium';
    final String pos = prefs.getString('bubblePos') ?? 'Right';
    final int w = _bubbleSize(size);

    await FlutterOverlayWindow.showOverlay(
      enableDrag: true,
      overlayTitle: 'Mindnote',
      overlayContent: 'Tap to open quick note',
      flag: OverlayFlag.defaultFlag,
      visibility: NotificationVisibility.visibilityPrivate,
      positionGravity: pos == 'Left'
          ? PositionGravity.left
          : PositionGravity.right,
      height: w,
      width: w,
      startPosition: const OverlayPosition(0, 350),
    );
    await FlutterOverlayWindow.shareData('bubble');
  }

  static Future<void> showReminderPopup({
    required String title,
    required String body,
  }) async {
    final bool granted = await FlutterOverlayWindow.isPermissionGranted();
    if (!granted) return;

    final bool isActive = await FlutterOverlayWindow.isActive();
    if (isActive) {
      await FlutterOverlayWindow.closeOverlay();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    await FlutterOverlayWindow.showOverlay(
      enableDrag: true,
      overlayTitle: 'Mindnote Reminder',
      overlayContent: title,
      flag: OverlayFlag.defaultFlag,
      visibility: NotificationVisibility.visibilityPublic,
      positionGravity: PositionGravity.right,
      height: 460,
      width: 340,
      startPosition: const OverlayPosition(0, 250),
    );
    await FlutterOverlayWindow.shareData('reminder|$title|$body');
  }

  static Future<void> closeBubble() async {
    final bool isActive = await FlutterOverlayWindow.isActive();
    if (isActive) {
      await FlutterOverlayWindow.closeOverlay();
    }
  }

  static Future<void> expandToMini() async {
    await FlutterOverlayWindow.resizeOverlay(340, 460, true);
  }

  static Future<void> shrinkToBubble() async {
    final prefs = await SharedPreferences.getInstance();
    final String size = prefs.getString('bubbleSize') ?? 'Medium';
    final int w = _bubbleSize(size);
    await FlutterOverlayWindow.resizeOverlay(w, w, true);
  }
}
