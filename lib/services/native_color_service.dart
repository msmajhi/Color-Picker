import 'dart:ffi';
import 'dart:ui';
import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

class NativeColorService {
  // Singleton pattern
  static final NativeColorService _instance = NativeColorService._internal();
  factory NativeColorService() => _instance;
  NativeColorService._internal();

  Color getPixelColorAtCursor() {
    final point = calloc<POINT>();

    try {
      // Get cursor position
      GetCursorPos(point);

      // Get device context for the entire screen
      final hdc = GetDC(NULL);

      // Get pixel color
      final colorRef = GetPixel(hdc, point.ref.x, point.ref.y);

      // Release device context
      ReleaseDC(NULL, hdc);

      // Extract RGB values
      // COLORREF is 0x00bbggrr
      final r = GetRValue(colorRef);
      final g = GetGValue(colorRef);
      final b = GetBValue(colorRef);

      return Color.fromARGB(255, r, g, b);
    } finally {
      free(point);
    }
  }

  Offset getCursorPosition() {
    final point = calloc<POINT>();
    try {
      GetCursorPos(point);
      return Offset(point.ref.x.toDouble(), point.ref.y.toDouble());
    } finally {
      free(point);
    }
  }
}
