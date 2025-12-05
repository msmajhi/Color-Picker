import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return ListView(
            children: [
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: settings.isDarkMode,
                onChanged: (value) => settings.toggleTheme(value),
              ),
              SwitchListTile(
                title: const Text('Always on Top'),
                value: settings.alwaysOnTop,
                onChanged: (value) => settings.toggleAlwaysOnTop(value),
              ),
              ListTile(
                title: const Text('Window Size'),
                subtitle: Text(
                  '${settings.settings.windowWidth.toInt()} x ${settings.settings.windowHeight.toInt()}',
                ),
                onTap: () {
                  _showWindowSizeDialog(context, settings);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showWindowSizeDialog(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Select Window Size'),
          children: [
            SimpleDialogOption(
              onPressed: () {
                settings.setWindowSize(400, 600);
                Navigator.pop(context);
              },
              child: const Text('Small (400 x 600)'),
            ),
            SimpleDialogOption(
              onPressed: () {
                settings.setWindowSize(800, 600);
                Navigator.pop(context);
              },
              child: const Text('Medium (800 x 600)'),
            ),
            SimpleDialogOption(
              onPressed: () {
                settings.setWindowSize(1024, 768);
                Navigator.pop(context);
              },
              child: const Text('Large (1024 x 768)'),
            ),
          ],
        );
      },
    );
  }
}
