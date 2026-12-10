import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/localization_service.dart';
import 'backup_restore_screen.dart';
import 'nisab_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
          title: Text('settings_title'.tr(context)), backgroundColor: Colors.teal),
      body: ListView(padding: const EdgeInsets.all(16.0), children: [
        // Language Card
        Card(
            child: Column(children: [
          ListTile(
              leading: const Icon(Icons.language, color: Colors.teal),
              title: Text('language_preference'.tr(context),
                  style: const TextStyle(fontWeight: FontWeight.bold))),
          const Divider(height: 1),
          _buildLanguageTile(context, 'English', 'en'),
          _buildLanguageTile(context, 'اردو (Urdu)', 'ur'),
          _buildLanguageTile(context, 'العربية (Arabic)', 'ar'),
          _buildLanguageTile(context, 'हिन्दी (Hindi)', 'hi'),
        ])),
        const SizedBox(height: 16),

        // Theme Card
        Card(
            child: Column(children: [
          ListTile(
            leading: const Icon(Icons.palette, color: Colors.teal),
            title: Text('theme'.tr(context),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          _buildThemeTile(context, 'light'.tr(context), 'light', Icons.light_mode),
          _buildThemeTile(context, 'dark'.tr(context), 'dark', Icons.dark_mode),
          _buildThemeTile(
              context, 'system'.tr(context), 'system', Icons.brightness_auto),
        ])),
        const SizedBox(height: 16),

        // Text size
        Card(
            child: Column(children: [
          ListTile(
            leading: const Icon(Icons.format_size, color: Colors.teal),
            title: Text('text_size'.tr(context),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SegmentedButton<double>(
              segments: [
                ButtonSegment(value: 0.9, label: Text('small'.tr(context))),
                ButtonSegment(value: 1.0, label: Text('normal'.tr(context))),
                ButtonSegment(value: 1.15, label: Text('large'.tr(context))),
              ],
              selected: {
                [0.9, 1.0, 1.15].reduce((a, b) =>
                    (a - provider.fontScale).abs() <= (b - provider.fontScale).abs()
                        ? a
                        : b)
              },
              onSelectionChanged: (value) =>
                  provider.setFontScale(value.first),
            ),
          ),
        ])),
        const SizedBox(height: 16),

        // Zakat rules & tools
        Card(
            child: Column(children: [
          ListTile(
            leading: const Icon(Icons.tune, color: Colors.teal),
            title: Text('zakat_settings'.tr(context),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.balance, color: Colors.teal),
            title: Text('nisab_settings'.tr(context)),
            subtitle: Text(provider.nisabMethod == 'gold'
                ? 'nisab_gold'.tr(context)
                : 'nisab_silver'.tr(context)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const NisabSettingsScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.backup, color: Colors.teal),
            title: Text('backup_restore'.tr(context)),
            subtitle: Text('backup_subtitle'.tr(context)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const BackupRestoreScreen())),
          ),
        ])),
        const SizedBox(height: 16),

        // Security
        Card(
            child: Column(children: [
          ListTile(
            leading: const Icon(Icons.lock, color: Colors.teal),
            title: Text('security'.tr(context),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.pin, color: Colors.teal),
            title: Text('app_lock'.tr(context)),
            subtitle: Text(provider.hasPin ? 'app_lock_on'.tr(context) : 'app_lock_off'.tr(context)),
            value: provider.hasPin,
            onChanged: (value) async {
              if (value) {
                await _promptNewPin(context, provider);
              } else {
                final ok = await _promptCurrentPin(context, provider);
                if (ok && context.mounted) {
                  await provider.removePin();
                  if (context.mounted) {
                    _snack(context, 'pin_removed'.tr(context));
                  }
                }
              }
            },
          ),
          if (provider.hasPin)
            ListTile(
              leading: const Icon(Icons.password, color: Colors.teal),
              title: Text('change_pin'.tr(context)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final ok = await _promptCurrentPin(context, provider);
                if (ok && context.mounted) {
                  await _promptNewPin(context, provider);
                }
              },
            ),
        ])),
        const SizedBox(height: 16),

        // Data Management Card
        Card(
            child: Column(children: [
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: Text('clear_data'.tr(context),
                style: const TextStyle(color: Colors.red)),
            onTap: () => _showClearDataDialog(context),
          ),
        ])),
      ]),
    );
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green));
  }

  Future<bool> _promptCurrentPin(
      BuildContext context, AppProvider provider) async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('enter_pin'.tr(context)),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 8,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(counterText: ''),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('cancel'.tr(context))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('continue'.tr(context))),
        ],
      ),
    );
    if (result != true) return false;
    final ok = await provider.verifyPin(controller.text);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('pin_wrong'.tr(context)),
              backgroundColor: Colors.red));
    }
    return ok;
  }

  Future<void> _promptNewPin(
      BuildContext context, AppProvider provider) async {
    final first = TextEditingController();
    final second = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('set_pin'.tr(context)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: first,
              obscureText: true,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                  labelText: 'set_pin'.tr(context), counterText: ''),
            ),
            TextField(
              controller: second,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                  labelText: 'confirm_pin'.tr(context), counterText: ''),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('cancel'.tr(context))),
          TextButton(
              onPressed: () {
                if (first.text.length < 4) {
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                      content: Text('pin_too_short'.tr(context))));
                  return;
                }
                if (first.text != second.text) {
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                      content: Text('pin_mismatch'.tr(context)),
                      backgroundColor: Colors.red));
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text('save'.tr(context))),
        ],
      ),
    );
    if (saved == true) {
      await provider.setPin(first.text);
      if (context.mounted) _snack(context, 'pin_set'.tr(context));
    }
  }

  Widget _buildLanguageTile(BuildContext context, String label, String code) {
    final provider = Provider.of<AppProvider>(context);
    final isSelected = provider.locale.languageCode == code;
    return ListTile(
      title: Text(label),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.teal) : null,
      tileColor: isSelected ? Colors.teal.withValues(alpha: 0.1) : null,
      onTap: () => provider.changeLanguage(code),
    );
  }

  Widget _buildThemeTile(
      BuildContext context, String label, String mode, IconData icon) {
    final provider = Provider.of<AppProvider>(context);
    final isSelected = provider.themeModePreference == mode;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.teal : Colors.grey),
      title: Text(label),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.teal) : null,
      tileColor: isSelected ? Colors.teal.withValues(alpha: 0.1) : null,
      onTap: () => provider.setThemeMode(mode),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text('clear_data'.tr(context)),
            content: Text('confirm_clear'.tr(context)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text('no'.tr(context))),
              TextButton(
                onPressed: () async {
                  await Provider.of<AppProvider>(context, listen: false)
                      .clearAllData();
                  if (context.mounted) {
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('saved_successfully'.tr(context)),
                        backgroundColor: Colors.green));
                  }
                },
                child:
                    Text('yes'.tr(context), style: const TextStyle(color: Colors.red)),
              ),
            ],
          );
        });
  }
}
