import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hawl_record.dart';
import '../models/zakat_calculation.dart';
import '../providers/app_provider.dart';
import '../services/hijri_service.dart';
import '../services/localization_service.dart';
import '../utils/formatting.dart';

class HawlTrackerScreen extends StatefulWidget {
  const HawlTrackerScreen({super.key});

  @override
  State<HawlTrackerScreen> createState() => _HawlTrackerScreenState();
}

class _HawlTrackerScreenState extends State<HawlTrackerScreen> {
  final _amountController = TextEditingController();
  late DateTime _startDate;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final record = Provider.of<AppProvider>(context, listen: false).hawlRecord;
    _startDate = record?.startDate ?? DateTime.now();
    if (record != null && record.wealthAtStart > 0) {
      _amountController.text = record.wealthAtStart.toStringAsFixed(0);
    }
    _loaded = true;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      helpText: 'hawl_start'.tr(context),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final amount = double.tryParse(_amountController.text) ?? 0;
    await provider.setHawl(startDate: _startDate, wealth: amount);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('hawl_saved'.tr(context)),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final record = provider.hawlRecord;

    return Scaffold(
      appBar: AppBar(
        title: Text('hawl_tracker'.tr(context)),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('hawl_start'.tr(context),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month, color: Colors.teal),
                    label: Text(
                      '${formatShortDate(_startDate)}  •  ${HijriDate.fromGregorian(_startDate).format(languageCode)}',
                    ),
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'hawl_amount'.tr(context),
                      suffixText: currencyCodeOf(context),
                      prefixIcon:
                          const Icon(Icons.savings, color: Colors.teal),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: Text('hawl_set'.tr(context)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (record == null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.event_note,
                        size: 48, color: Theme.of(context).disabledColor),
                    const SizedBox(height: 12),
                    Text('hawl_not_set'.tr(context),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            )
          else
            _HawlStatusCard(record: record, languageCode: languageCode),
          if (record != null) ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('hawl_reset'.tr(context)),
                      content: Text('hawl_reset_confirm'.tr(context)),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text('no'.tr(context))),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text('yes'.tr(context),
                                style: const TextStyle(color: Colors.red))),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await provider.clearHawl();
                    _amountController.clear();
                  }
                },
                icon: const Icon(Icons.restart_alt, color: Colors.red),
                label: Text('hawl_reset'.tr(context),
                    style: const TextStyle(color: Colors.red)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HawlStatusCard extends StatelessWidget {
  final HawlRecord record;
  final String languageCode;

  const _HawlStatusCard({required this.record, required this.languageCode});

  @override
  Widget build(BuildContext context) {
    final due = record.isDue;
    final hijriDue = HijriDate.fromGregorian(record.dueDate);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: due
                ? [Colors.green, Colors.lightGreen]
                : [Colors.teal, Colors.tealAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(due ? Icons.celebration : Icons.hourglass_bottom,
                    color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    due ? 'hawl_due_now'.tr(context) : 'hawl_progress'.tr(context),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: record.progress,
                minHeight: 10,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            if (!due)
              Text(
                '${record.daysRemaining} ${'days_remaining'.tr(context)}',
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.flag, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${'hawl_due'.tr(context)}: ${formatShortDate(record.dueDate)} (${hijriDue.format(languageCode)})',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
            if (record.wealthAtStart > 0) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.payments, color: Colors.white70, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    '${'zakat_due'.tr(context)}: ${formatCurrency(context, record.wealthAtStart * ZakatCalculation.zakatRate)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Text(
              due
                  ? 'hawl_due_help'.tr(context)
                  : 'hawl_keep_help'.tr(context),
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
