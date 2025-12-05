import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ScreenPickerOverlay extends StatefulWidget {
  final Uint8List imageBytes;
  final VoidCallback onCancel;
  final Function(Color) onColorSelected;

  const ScreenPickerOverlay({
    super.key,
    required this.imageBytes,
    required this.onCancel,
    required this.onColorSelected,
  });

  @override
  State<ScreenPickerOverlay> createState() => _ScreenPickerOverlayState();
}

class _ScreenPickerOverlayState extends State<ScreenPickerOverlay> {
  Offset? _cursorPosition;
  Color? _hoverColor;
  img.Image? _decodedImage;
  final GlobalKey _imageKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _decodeImage();
  }

  Future<void> _decodeImage() async {
    final decoded = img.decodeImage(widget.imageBytes);
    if (decoded != null) {
      setState(() {
        _decodedImage = decoded;
      });
    }
  }

  Color _getColorAt(Offset position, Size widgetSize) {
    if (_decodedImage == null) return Colors.black;

    // Map widget coordinates to image coordinates
    // Assuming BoxFit.contain or BoxFit.fill.
    // Since we are full screen and screenshot is full screen, it should match 1:1 if we use BoxFit.fill or if aspect ratio matches.

    // However, screen scaling (DPI) might affect this.
    // For simplicity, we assume the screenshot matches the logical size or we need to handle scaling.
    // screen_capturer usually returns the physical pixel image.
    // Flutter works in logical pixels.

    // Let's try to map relative position.
    final double xRatio = position.dx / widgetSize.width;
    final double yRatio = position.dy / widgetSize.height;

    final int x = (xRatio * _decodedImage!.width).round().clamp(
      0,
      _decodedImage!.width - 1,
    );
    final int y = (yRatio * _decodedImage!.height).round().clamp(
      0,
      _decodedImage!.height - 1,
    );

    final pixel = _decodedImage!.getPixel(x, y);
    return Color.fromARGB(
      pixel.a.toInt(),
      pixel.r.toInt(),
      pixel.g.toInt(),
      pixel.b.toInt(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: MouseRegion(
              cursor: SystemMouseCursors.none,
              onHover: (event) {
                setState(() {
                  _cursorPosition = event.position;
                  if (_decodedImage != null) {
                    final RenderBox? box =
                        _imageKey.currentContext?.findRenderObject()
                            as RenderBox?;
                    if (box != null) {
                      _hoverColor = _getColorAt(event.position, box.size);
                    }
                  }
                });
              },
              child: GestureDetector(
                onTap: () {
                  if (_hoverColor != null) {
                    widget.onColorSelected(_hoverColor!);
                  }
                },
                child: Image.memory(
                  widget.imageBytes,
                  key: _imageKey,
                  fit: BoxFit.fill, // Force fill to match screen
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ),
          if (_cursorPosition != null && _hoverColor != null)
            Positioned(
              left: _cursorPosition!.dx - 50,
              top: _cursorPosition!.dy - 50,
              child: IgnorePointer(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Stack(
                      children: [
                        // Magnifier content would go here (zoomed image)
                        // For now, just show the color
                        Container(color: _hoverColor),
                        Center(
                          child: Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            top: 20,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: widget.onCancel,
            ),
          ),
        ],
      ),
    );
  }
}
