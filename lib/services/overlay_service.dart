import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OverlayService {
  // BUBBLE KAMIKKA
  static Future<void> showBubble() async {
    bool granted = await FlutterOverlayWindow.isPermissionGranted();
    if (!granted) {
      await FlutterOverlayWindow.requestPermission();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    bool show = prefs.getBool('bubble') ?? true;
    if (!show) return;

    String size = prefs.getString('bubbleSize') ?? 'Medium';
    String pos = prefs.getString('bubblePos') ?? 'Right';

    int w = 70;
    if (size == 'Small') w = 55;
    if (size == 'Large') w = 90;

    await FlutterOverlayWindow.showOverlay(
      enableDrag: true,
      overlayTitle: "Mindnote",
      overlayContent: 'Bubble',
      flag: OverlayFlag.defaultFlag,
      visibility: NotificationVisibility.visibilityPrivate,
      positionGravity: pos == 'Left'
          ? PositionGravity.left
          : PositionGravity.right,
      height: w,
      width: w,
    );
  }

  static Future<void> closeBubble() async {
    await FlutterOverlayWindow.closeOverlay();
  }

  static Future<void> expandToMini() async {
    await FlutterOverlayWindow.resizeOverlay(320, 420, true);
  }

  static Future<void> shrinkToBubble() async {
    await FlutterOverlayWindow.resizeOverlay(70, 70, true);
  }
}
