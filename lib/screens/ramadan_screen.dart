import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/hijri_service.dart';
import '../services/localization_service.dart';
import '../utils/formatting.dart';
import 'fitr_screen.dart';

class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key});

  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  final _goalController = TextEditingController();
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (provider.sadaqahGoal > 0) {
      _goalController.text = provider.sadaqahGoal.toStringAsFixed(0);
    }
    _loaded = true;
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final hijri = HijriDate.fromGregorian(today);

    final bool inRamadan = hijri.month == 9;
    final int daysThisRamadan =
        HijriDate.daysInMonth(hijri.year, 9) - hijri.day + 1;

    DateTime nextRamadan;
    if (inRamadan) {
      nextRamadan = today;
    } else {
      var target = HijriDate.toGregorian(hijri.year, 9, 1);
      if (target.isBefore(today)) {
        target = HijriDate.toGregorian(hijri.year + 1, 9, 1);
      }
      nextRamadan = DateTime(target.year, target.month, target.day);
    }
    final daysToRamadan = nextRamadan.difference(today).inDays;

    final eidDate = inRamadan
        ? HijriDate.toGregorian(hijri.year, 10, 1)
        : HijriDate.toGregorian(
            HijriDate.fromGregorian(nextRamadan).year, 10, 1);

    final goal = double.tryParse(_goalController.text) ?? provider.sadaqahGoal;

    return Scaffold(
      appBar: AppBar(
        title: Text('ramadan_mode'.tr(context)),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Icon(Icons.nights_stay,
                      color: Colors.amberAccent, size: 44),
                  const SizedBox(height: 10),
                  Text(
                    hijri.format(languageCode),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    inRamadan
                        ? '${'ramadan_day'.tr(context)} ${hijri.day} — $daysThisRamadan ${'days_remaining'.tr(context)}'
                        : '$daysToRamadan ${'days_to_ramadan'.tr(context)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _pill(
                        context,
                        Icons.celebration,
                        'eid_al_fitr'.tr(context),
                        formatShortDate(eidDate),
                      ),
                      if (!inRamadan)
                        _pill(
                          context,
                          Icons.nightlight_round,
                          'ramadan'.tr(context),
                          formatShortDate(nextRamadan),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.volunteer_activism,
                          color: Colors.orange),
                      const SizedBox(width: 8),
                      Text('sadaqah_goal'.tr(context),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _goalController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (value) => provider
                        .setSadaqahGoal(double.tryParse(value) ?? 0),
                    decoration: InputDecoration(
                      labelText: 'sadaqah_goal'.tr(context),
                      suffixText: '${currencyCodeOf(context)}/${'day'.tr(context)}',
                      prefixIcon: const Icon(Icons.savings, color: Colors.teal),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${'sadaqah_note'.tr(context)} — ${formatCurrency(context, goal * 30)} / ${'thirty_days'.tr(context)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await provider
                          .setSadaqahGoal(double.tryParse(_goalController.text) ?? 0);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('saved_successfully'.tr(context)),
                            backgroundColor: Colors.green),
                      );
                    },
                    icon: const Icon(Icons.save),
                    label: Text('save'.tr(context)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: const Icon(Icons.rice_bowl, color: Colors.orange),
              title: Text('fitr_calculator'.tr(context),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('fitr_subtitle'.tr(context)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const FitrScreen())),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Colors.teal, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'ramadan_help'.tr(context),
                      style: const TextStyle(fontSize: 12, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(
      BuildContext context, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.amberAccent, size: 20),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}
