import 'package:flutter/material.dart';
import 'package:screen_capturer/screen_capturer.dart';
import 'package:window_manager/window_manager.dart';
import '../widgets/screen_picker_overlay.dart';

class ScreenPickerService {
  Future<Color?> pickColor(BuildContext context) async {
    // 1. Get current window state to restore later
    final Size originalSize = await windowManager.getSize();
    final Offset originalPosition = await windowManager.getPosition();
    final bool wasAlwaysOnTop = await windowManager.isAlwaysOnTop();

    try {
      // 2. Hide window or minimize to capture clean screenshot?
      // If we hide, we might lose context.
      // Better to minimize, capture, then restore to full screen.
      await windowManager.minimize();

      // Wait for animation
      await Future.delayed(const Duration(milliseconds: 500));

      // 3. Capture screen
      CapturedData? capturedData = await screenCapturer.capture(
        mode: CaptureMode.screen, // Capture entire screen
        silent: true,
      );

      if (capturedData == null || capturedData.imageBytes == null) {
        // Restore and return null
        await _restoreWindow(originalSize, originalPosition, wasAlwaysOnTop);
        return null;
      }

      // 4. Set window to full screen and show overlay
      // We need to bring the app back, make it full screen and transparent/frameless if possible?
      // Or just maximize it.
      await windowManager.restore();
      await windowManager.setFullScreen(true);

      // Wait for window to be ready
      await Future.delayed(const Duration(milliseconds: 200));

      if (!context.mounted) return null;

      // 5. Show overlay
      Color? selectedColor = await showDialog<Color>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.transparent, // Important
        builder: (context) => ScreenPickerOverlay(
          imageBytes: capturedData.imageBytes!,
          onCancel: () => Navigator.of(context).pop(),
          onColorSelected: (color) => Navigator.of(context).pop(color),
        ),
      );

      // 6. Restore window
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
