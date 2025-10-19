// features/settings/settings_screen.dart
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          _buildSettingsSection(
            title: 'App Settings',
            children: [
              _buildSettingsSwitch(
                'Daily Reminders',
                'Get reminders to log your mood',
                Icons.notifications,
                false,
                (value) {},
              ),
              _buildSettingsSwitch(
                'Dark Mode',
                'Use dark theme',
                Icons.dark_mode,
                false,
                (value) {},
              ),
            ],
          ),
          _buildSettingsSection(
            title: 'Data Management',
            children: [
              _buildSettingsItem(
                'Export Data',
                'Export your mood history',
                Icons.download,
                () {},
              ),
              _buildSettingsItem(
                'Clear All Data',
                'Delete all mood entries',
                Icons.delete,
                () {},
              ),
            ],
          ),
          _buildSettingsSection(
            title: 'About',
            children: [
              _buildSettingsItem(
                'Privacy Policy',
                'How we handle your data',
                Icons.privacy_tip,
                () {},
              ),
              _buildSettingsItem(
                'Rate App',
                'Share your feedback',
                Icons.star,
                () {},
              ),
              _buildSettingsItem(
                'Version Info',
                'Version 1.0.0',
                Icons.info,
                () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildSettingsSwitch(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}