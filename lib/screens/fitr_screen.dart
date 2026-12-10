import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/localization_service.dart';
import '../utils/formatting.dart';

class FitrScreen extends StatefulWidget {
  const FitrScreen({super.key});

  @override
  State<FitrScreen> createState() => _FitrScreenState();
}

class _FitrScreenState extends State<FitrScreen> {
  static const double saaKg = 3.0; // one saa' of the staple food

  final _priceController = TextEditingController();
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (provider.fitrPrice > 0) {
      _priceController.text = provider.fitrPrice.toStringAsFixed(2);
    }
    _loaded = true;
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  String _foodLabel(BuildContext context, String food) {
    switch (food) {
      case 'barley':
        return 'barley'.tr(context);
      case 'dates':
        return 'dates'.tr(context);
      case 'raisins':
        return 'raisins'.tr(context);
      default:
        return 'wheat'.tr(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final price = double.tryParse(_priceController.text) ?? 0;
    final perPerson = saaKg * price;
    final total = perPerson * provider.fitrHousehold;

    return Scaffold(
      appBar: AppBar(
        title: Text('fitr_calculator'.tr(context)),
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
                  Row(
                    children: [
                      const Icon(Icons.groups, color: Colors.teal),
                      const SizedBox(width: 8),
                      Text('household_size'.tr(context),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: provider.fitrHousehold > 1
                            ? () => provider
                                .setFitrHousehold(provider.fitrHousehold - 1)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Text('${provider.fitrHousehold}',
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.bold)),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => provider
                            .setFitrHousehold(provider.fitrHousehold + 1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Text('staple_food'.tr(context),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['wheat', 'barley', 'dates', 'raisins']
                        .map((food) => ChoiceChip(
                              label: Text(_foodLabel(context, food)),
                              selected: provider.fitrFood == food,
                              onSelected: (_) => provider.setFitrFood(food),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (value) {
                      provider.setFitrPrice(double.tryParse(value) ?? 0);
                    },
                    decoration: InputDecoration(
                      labelText: 'price_per_kg'.tr(context),
                      suffixText: '${currencyCodeOf(context)}/kg',
                      prefixIcon:
                          const Icon(Icons.sell, color: Colors.teal),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'fitr_note'.tr(context),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await provider
                          .setFitrPrice(double.tryParse(_priceController.text) ?? 0);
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
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.volunteer_activism,
                      color: Colors.white, size: 40),
                  const SizedBox(height: 8),
                  Text('fitr_total'.tr(context),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(formatCurrency(context, total),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    '${'fitr_per_person'.tr(context)}: ${formatCurrency(context, perPerson)}',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${provider.fitrHousehold} × ${saaKg.toStringAsFixed(0)} kg ${_foodLabel(context, provider.fitrFood)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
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
                      'fitr_help'.tr(context),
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
}
