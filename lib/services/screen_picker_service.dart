import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import '../widgets/screen_picker_overlay.dart';

class ScreenPickerService {
  Future<Color?> pickColor(BuildContext context) async {
    final Size originalSize = await windowManager.getSize();
    final Offset originalPosition = await windowManager.getPosition();
    final bool wasAlwaysOnTop = await windowManager.isAlwaysOnTop();

    try {
      // 1. Prepare window for "overlay" mode
      await windowManager.setFullScreen(true);
      await windowManager.setAlwaysOnTop(true);

      // Wait for window to resize
      await Future.delayed(const Duration(milliseconds: 100));

      if (!context.mounted) return null;

      // 2. Show overlay using Navigator.push
      // We use a transparent PageRoute to replace the current view visually
      // but we need opaque: false? No, we want opaque: true so the previous route is NOT painted.
      // But if opaque: true, we need to ensure the background is transparent.
      // Flutter's default page background is usually white/black.
      // We need a PageRouteBuilder that builds a transparent page.

      Color? selectedColor = await Navigator.push<Color>(
        context,
        PageRouteBuilder(
          opaque:
              true, // Replaces the underlying route (so Home is not painted)
          pageBuilder: (context, animation, secondaryAnimation) =>
              const ScreenPickerPage(),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          barrierColor: Colors.transparent,
        ),
      );

      // 3. Restore window
      await _restoreWindow(originalSize, originalPosition, wasAlwaysOnTop);

      return selectedColor;
    } catch (e) {
      debugPrint('Error picking color: $e');
      await _restoreWindow(originalSize, originalPosition, wasAlwaysOnTop);
      return null;
    }
  }

  Future<void> _restoreWindow(
    Size size,
    Offset position,
    bool alwaysOnTop,
  ) async {
    await windowManager.setFullScreen(false);
    await windowManager.setSize(size);
    await windowManager.setPosition(position);
    await windowManager.setAlwaysOnTop(alwaysOnTop);
  }
}
