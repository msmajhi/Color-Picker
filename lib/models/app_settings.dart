import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 1)
class AppSettings extends HiveObject {
  @HiveField(0)
  bool isDarkMode;

  @HiveField(1)
  bool alwaysOnTop;

  @HiveField(2)
  double windowWidth;

  @HiveField(3)
  double windowHeight;

  AppSettings({
    this.isDarkMode = true, // Default to dark mode as it looks more modern
    this.alwaysOnTop = false,
    this.windowWidth = 400,
    this.windowHeight = 600,
  });
}
