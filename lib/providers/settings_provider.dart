import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:window_manager/window_manager.dart';
import '../models/app_settings.dart';

class SettingsProvider with ChangeNotifier {
  late Box<AppSettings> _box;
  late AppSettings _settings;
  bool _isInitialized = false;

  AppSettings get settings => _settings;
  bool get isInitialized => _isInitialized;

  bool get isDarkMode => _settings.isDarkMode;
  bool get alwaysOnTop => _settings.alwaysOnTop;

  Future<void> init() async {
    _box = await Hive.openBox<AppSettings>('settings');
    if (_box.isEmpty) {
      _settings = AppSettings();
      await _box.add(_settings);
    } else {
      _settings = _box.getAt(0)!;
    }

    await windowManager.setAlwaysOnTop(_settings.alwaysOnTop);

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDark) async {
    _settings.isDarkMode = isDark;
    await _settings.save();
    notifyListeners();
  }

  Future<void> toggleAlwaysOnTop(bool value) async {
    _settings.alwaysOnTop = value;
    await _settings.save();
    await windowManager.setAlwaysOnTop(value);
    notifyListeners();
  }

  Future<void> setWindowSize(double width, double height) async {
    _settings.windowWidth = width;
    _settings.windowHeight = height;
    await _settings.save();
    await windowManager.setSize(Size(width, height));
    notifyListeners();
  }
}
