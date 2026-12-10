import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/localization_service.dart';

class NisabSettingsScreen extends StatelessWidget {
  const NisabSettingsScreen({super.key});

  Widget _methodTile(
    BuildContext context, {
    required String value,
    required String selected,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isSelected = value == selected;
    return ListTile(
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: isSelected ? Colors.teal : Colors.grey,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      tileColor: isSelected ? Colors.teal.withValues(alpha: 0.08) : null,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('nisab_settings'.tr(context)),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.balance, color: Colors.teal),
                  title: Text('nisab_method'.tr(context),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                _methodTile(
                  context,
                  value: 'silver',
                  selected: provider.nisabMethod,
                  title: 'nisab_silver'.tr(context),
                  subtitle: 'nisab_silver_help'.tr(context),
                  onTap: () => provider.setNisabMethod('silver'),
                ),
                _methodTile(
                  context,
                  value: 'gold',
                  selected: provider.nisabMethod,
                  title: 'nisab_gold'.tr(context),
                  subtitle: 'nisab_gold_help'.tr(context),
                  onTap: () => provider.setNisabMethod('gold'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.diamond, color: Colors.teal),
                  title: Text('personal_jewelry'.tr(context)),
                  subtitle: Text('personal_jewelry_help'.tr(context)),
                  value: provider.jewelryExempt,
                  onChanged: provider.setJewelryExempt,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.menu_book, color: Colors.teal),
                      const SizedBox(width: 8),
                      Text('explanation'.tr(context),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('nisab_basis_info'.tr(context),
                      style: const TextStyle(fontSize: 12, height: 1.6)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
