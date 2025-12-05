import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/palette_provider.dart';
import '../services/screen_picker_service.dart';
import '../widgets/palette_card.dart';
import 'settings_screen.dart';
import 'palette_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Color Palette'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<PaletteProvider>(
        builder: (context, provider, child) {
          if (provider.palettes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.palette_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No palettes yet',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _createNewPalette(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Create New'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.palettes.length,
            itemBuilder: (context, index) {
              final palette = provider.palettes[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PaletteCard(
                  palette: palette,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PaletteDetailScreen(paletteId: palette.id),
                      ),
                    );
                  },
                  onDelete: () => provider.deletePalette(palette.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final color = await ScreenPickerService().pickColor(context);
          if (color != null && context.mounted) {
            _showAddToPaletteDialog(context, color);
          }
        },
        icon: const Icon(Icons.colorize),
        label: const Text('Pick Color'),
      ),
    );
  }

  void _createNewPalette(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController colorController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Palette'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Palette Name',
                hintText: 'My Awesome Palette',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: colorController,
              decoration: InputDecoration(
                labelText: 'Paste Color (Optional)',
                hintText: '#FF0000 or 255,0,0',
                helperText: 'Leave empty to start with no colors',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.content_paste),
                  onPressed: () async {
                    final data = await Clipboard.getData(Clipboard.kTextPlain);
                    if (data?.text != null) {
                      colorController.text = data!.text!;
                    }
                  },
                  tooltip: 'Paste from Clipboard',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                List<Color> initialColors = [];
                if (colorController.text.isNotEmpty) {
                  final color = _parseColor(colorController.text);
                  if (color != null) {
                    initialColors.add(color);
                  }
                }
                context.read<PaletteProvider>().addPalette(
                  nameController.text,
                  initialColors,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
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

  void _showAddToPaletteDialog(BuildContext context, Color color) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Color Picked'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            Text('Add to existing palette or create new?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _createNewPaletteWithColor(context, color);
            },
            child: const Text('New Palette'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showSelectPaletteDialog(context, color);
            },
            child: const Text('Existing'),
          ),
        ],
      ),
    );
  }

  void _createNewPaletteWithColor(BuildContext context, Color color) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Palette'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Palette Name'),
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
                context.read<PaletteProvider>().addPalette(controller.text, [
                  color,
                ]);
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showSelectPaletteDialog(BuildContext context, Color color) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Palette'),
        content: SizedBox(
          width: double.maxFinite,
          child: Consumer<PaletteProvider>(
            builder: (context, provider, _) {
              return ListView.builder(
                shrinkWrap: true,
                itemCount: provider.palettes.length,
                itemBuilder: (context, index) {
                  final palette = provider.palettes[index];
                  return ListTile(
                    title: Text(palette.name),
                    onTap: () {
                      List<Color> newColors = palette.colors
                          .map((c) => Color(c))
                          .toList();
                      newColors.add(color);
                      provider.updatePalette(
                        palette.id,
                        palette.name,
                        newColors,
                      );
                      Navigator.pop(context);
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
