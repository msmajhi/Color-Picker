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
          body: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
            ),
            itemCount: palette.colors.length + 1,
            itemBuilder: (context, index) {
              if (index == palette.colors.length) {
                return InkWell(
                  onTap: () async {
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
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add, size: 32),
                  ),
                );
              }

              final color = Color(palette.colors[index]);
              return InkWell(
                onTap: () => _showColorDetails(context, color),
                onLongPress: () {
                  List<Color> newColors = palette.colors
                      .map((c) => Color(c))
                      .toList();
                  newColors.removeAt(index);
                  provider.updatePalette(palette.id, palette.name, newColors);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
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
            _buildColorRow(context, 'HEX', '#${color.hex}'),
            _buildColorRow(
              context,
              'RGB',
              '${color.red}, ${color.green}, ${color.blue}',
            ),
          ],
        ),
      ),
    );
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
