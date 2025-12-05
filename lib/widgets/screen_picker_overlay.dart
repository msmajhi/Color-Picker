import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../services/native_color_service.dart';

class ScreenPickerPage extends StatefulWidget {
  const ScreenPickerPage({super.key});

  @override
  State<ScreenPickerPage> createState() => _ScreenPickerPageState();
}

class _ScreenPickerPageState extends State<ScreenPickerPage> {
  Timer? _timer;
  Color _currentColor = Colors.black;
  Offset _cursorPosition = Offset.zero;
  final NativeColorService _nativeService = NativeColorService();

  @override
  void initState() {
    super.initState();
    // Poll for cursor position and color
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      setState(() {
        _cursorPosition = _nativeService.getCursorPosition();
        _currentColor = _nativeService.getPixelColorAtCursor();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (event.buttons == kSecondaryButton) {
      // Right click -> Cancel
      Navigator.of(context).pop(null);
    } else if (event.buttons == kPrimaryButton) {
      // Left click -> Pick
      Navigator.of(context).pop(_currentColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.of(context).devicePixelRatio;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Listener(
        onPointerDown: _handlePointerDown,
        behavior: HitTestBehavior.translucent, // Catch all clicks
        child: Stack(
          children: [
            // Full screen transparent container to ensure we catch events everywhere
            Container(color: Colors.transparent),

            // Magnifier / Info Widget
            Positioned(
              left: (_cursorPosition.dx / dpr) + 15, // Offset in logical pixels
              top: (_cursorPosition.dy / dpr) + 15,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _currentColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '#${_currentColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                          Text(
                            'RGB: ${(_currentColor.r * 255).round()}, ${(_currentColor.g * 255).round()}, ${(_currentColor.b * 255).round()}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
