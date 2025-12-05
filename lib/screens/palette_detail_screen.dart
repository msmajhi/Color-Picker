import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import '../providers/palette_provider.dart';
import '../models/palette_model.dart';
import '../services/screen_picker_service.dart';

class PaletteDetailScreen extends StatelessWidget {
  final String paletteId;

  const PaletteDetailScreen({super.key, required this.paletteId});

  @override
  Widget build(BuildContext context) {
    return Consumer<PaletteProvider>(
      builder: (context, provider, _) {
        final Palette palette;
        try {
          palette = provider.palettes.firstWhere((p) => p.id == paletteId);
        } catch (e) {
          return const Scaffold(body: Center(child: Text('Palette not found')));
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(palette.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editPaletteName(context, provider, palette),
              ),
            ],
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: palette.colors.length + 1,
            itemBuilder: (context, index) {
              if (index == palette.colors.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: MenuAnchor(
                    builder: (context, controller, child) {
                      return ElevatedButton.icon(
                        onPressed: () {
                          if (controller.isOpen) {
                            controller.close();
                          } else {
                            controller.open();
                          }
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Color'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      );
                    },
                    menuChildren: [
                      MenuItemButton(
                        leadingIcon: const Icon(Icons.colorize),
                        child: const Text('Pick from Screen'),
                        onPressed: () async {
                          final color = await ScreenPickerService().pickColor(
                            context,
                          );
                          if (color != null) {
                            List<Color> newColors = palette.colors
                                .map((c) => Color(c))
                                .toList();
                            newColors.add(color);
                            provider.updatePalette(
                              palette.id,
                              palette.name,
                              newColors,
                            );
                          }
                        },
                      ),
                      MenuItemButton(
                        leadingIcon: const Icon(Icons.paste),
                        child: const Text('Paste Color Code'),
                        onPressed: () =>
                            _showPasteColorDialog(context, provider, palette),
                      ),
                    ],
                  ),
                );
              }

              final color = Color(palette.colors[index]);
              final hexCode = '#${color.hex.toUpperCase()}';

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  title: Text(
                    hexCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'RGB: ${(color.r * 255).round()}, ${(color.g * 255).round()}, ${(color.b * 255).round()}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: hexCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Copied $hexCode')),
                          );
                        },
                        tooltip: 'Copy Hex',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          List<Color> newColors = palette.colors
                              .map((c) => Color(c))
                              .toList();
                          newColors.removeAt(index);
                          provider.updatePalette(
                            palette.id,
                            palette.name,
                            newColors,
                          );
                        },
                        tooltip: 'Remove Color',
                      ),
                    ],
                  ),
                  onTap: () => _showColorDetails(context, color),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _editPaletteName(
    BuildContext context,
    PaletteProvider provider,
    Palette palette,
  ) {
    final TextEditingController controller = TextEditingController(
      text: palette.name,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Palette'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                List<Color> currentColors = palette.colors
                    .map((c) => Color(c))
                    .toList();
                provider.updatePalette(
                  palette.id,
                  controller.text,
                  currentColors,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showColorDetails(BuildContext context, Color color) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            _buildColorRow(context, 'HEX', '#${color.hex.toUpperCase()}'),
            _buildColorRow(
              context,
              'RGB',
              '${(color.r * 255).round()}, ${(color.g * 255).round()}, ${(color.b * 255).round()}',
            ),
          ],
        ),
      ),
    );
  }

  void _showPasteColorDialog(
    BuildContext context,
    PaletteProvider provider,
    Palette palette,
  ) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paste Color'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Color Code',
            hintText: '#FF0000 or 255,0,0',
            suffixIcon: IconButton(
              icon: const Icon(Icons.content_paste),
              onPressed: () async {
                final data = await Clipboard.getData(Clipboard.kTextPlain);
                if (data?.text != null) {
                  controller.text = data!.text!;
                }
              },
              tooltip: 'Paste from Clipboard',
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final color = _parseColor(controller.text);
                if (color != null) {
                  List<Color> newColors = palette.colors
                      .map((c) => Color(c))
                      .toList();
                  newColors.add(color);
                  provider.updatePalette(palette.id, palette.name, newColors);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid color format')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Color? _parseColor(String input) {
    input = input.trim();
    if (input.startsWith('#')) {
      input = input.substring(1);
    }

    // Try parsing as Hex
    if (input.length == 6 || input.length == 8) {
      if (input.length == 6) input = 'FF$input';
      try {
        return Color(int.parse('0x$input'));
      } catch (_) {}
    }

    // Try parsing as RGB (r,g,b)
    if (input.contains(',')) {
      final parts = input.split(',');
      if (parts.length == 3) {
        try {
          final r = int.parse(parts[0].trim());
          final g = int.parse(parts[1].trim());
          final b = int.parse(parts[2].trim());
          return Color.fromARGB(255, r, g, b);
        } catch (_) {}
      }
    }

    return null;
  }

  Widget _buildColorRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              Text(value),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.copy, size: 16),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Copied $value')));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
