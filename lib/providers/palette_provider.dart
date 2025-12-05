import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/palette_model.dart';

class PaletteProvider with ChangeNotifier {
  late Box<Palette> _box;
  List<Palette> _palettes = [];
  bool _isInitialized = false;

  List<Palette> get palettes => _palettes;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    _box = await Hive.openBox<Palette>('palettes');
    _palettes = _box.values.toList();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> addPalette(String name, List<Color> colors) async {
    final palette = Palette(
      id: const Uuid().v4(),
      name: name,
      colors: colors.map((c) => c.toARGB32()).toList(),
    );
    await _box.add(palette);
    _palettes.add(palette);
    notifyListeners();
  }

  Future<void> deletePalette(String id) async {
    final palette = _palettes.firstWhere((p) => p.id == id);
    await palette.delete();
    _palettes.remove(palette);
    notifyListeners();
  }

  Future<void> updatePalette(String id, String name, List<Color> colors) async {
    final palette = _palettes.firstWhere((p) => p.id == id);
    palette.name = name;
    palette.colors = colors.map((c) => c.toARGB32()).toList();
    await palette.save();
    notifyListeners();
  }
}
