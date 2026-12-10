import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/localization_service.dart';
import 'backup_restore_screen.dart';
import 'fitr_screen.dart';
import 'hawl_tracker_screen.dart';
import 'nisab_settings_screen.dart';
import 'ramadan_screen.dart';
import 'rate_history_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('tools_title'.tr(context)),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _toolCard(
            context,
            icon: Icons.event_repeat,
            color: Colors.indigo,
            title: 'hawl_tracker'.tr(context),
            subtitle: 'hawl_subtitle'.tr(context),
            trailing: provider.hawlRecord?.isDue == true
                ? _badge(context, 'hawl_due_now'.tr(context), Colors.green)
                : null,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const HawlTrackerScreen())),
          ),
          const SizedBox(height: 12),
          _toolCard(
            context,
            icon: Icons.rice_bowl,
            color: Colors.orange,
            title: 'fitr_calculator'.tr(context),
            subtitle: 'fitr_subtitle'.tr(context),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const FitrScreen())),
          ),
          const SizedBox(height: 12),
          _toolCard(
            context,
            icon: Icons.nightlight_round,
            color: Colors.deepPurple,
            title: 'ramadan_mode'.tr(context),
            subtitle: 'ramadan_subtitle'.tr(context),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RamadanScreen())),
          ),
          const SizedBox(height: 12),
          _toolCard(
            context,
            icon: Icons.show_chart,
            color: Colors.teal,
            title: 'rate_history'.tr(context),
            subtitle: 'rate_history_subtitle'.tr(context),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RateHistoryScreen())),
          ),
          const SizedBox(height: 12),
          _toolCard(
            context,
            icon: Icons.tune,
            color: Colors.blueGrey,
            title: 'nisab_settings'.tr(context),
            subtitle: 'nisab_settings_subtitle'.tr(context),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NisabSettingsScreen())),
          ),
          const SizedBox(height: 12),
          _toolCard(
            context,
            icon: Icons.backup,
            color: Colors.brown,
            title: 'backup_restore'.tr(context),
            subtitle: 'backup_subtitle'.tr(context),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const BackupRestoreScreen())),
          ),
          const SizedBox(height: 24),
          Text(
            'tools_footer'.tr(context),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _toolCard(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(subtitle, style: const TextStyle(fontSize: 12)),
        ),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
