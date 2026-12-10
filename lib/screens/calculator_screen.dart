import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/zakat_calculation.dart';
import '../services/localization_service.dart';
import '../utils/formatting.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _cashController = TextEditingController();
  final _goldController = TextEditingController();
  final _silverController = TextEditingController();
  final _businessController = TextEditingController();
  final _propertiesController = TextEditingController();
  final _sharesController = TextEditingController();
  final _receivableController = TextEditingController();
  final _cryptoController = TextEditingController();
  final _retirementController = TextEditingController();
  final _rentalController = TextEditingController();
  final _produceController = TextEditingController();
  final _livestockController = TextEditingController();
  final _otherController = TextEditingController();
  final _loansController = TextEditingController();
  final _billsController = TextEditingController();
  ZakatCalculation? _calculation;
  bool _showResults = false;
  double _goldPurity = 1.0;
  double _silverPurity = 1.0;
  bool _unitIsTola = false;
  bool _goldExempt = false;
  double _ushrRate = 0.05;
  String _nisabMethod = 'silver';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _nisabMethod = provider.nisabMethod;
    _goldExempt = provider.jewelryExempt;
    if (provider.lastCalculation != null) {
      final calc = provider.lastCalculation!;
      _cashController.text =
          calc.cashInHand > 0 ? calc.cashInHand.toString() : '';
      _goldController.text =
          calc.goldWeight > 0 ? calc.goldWeight.toString() : '';
      _silverController.text =
          calc.silverWeight > 0 ? calc.silverWeight.toString() : '';
      _goldPurity = calc.goldPurity;
      _silverPurity = calc.silverPurity;
      _businessController.text =
          calc.businessAssets > 0 ? calc.businessAssets.toString() : '';
      _propertiesController.text =
          calc.investmentProperties > 0 ? calc.investmentProperties.toString() : '';
      _sharesController.text =
          calc.sharesSecurities > 0 ? calc.sharesSecurities.toString() : '';
      _receivableController.text =
          calc.receivableLoans > 0 ? calc.receivableLoans.toString() : '';
      _cryptoController.text =
          calc.cryptocurrency > 0 ? calc.cryptocurrency.toString() : '';
      _retirementController.text =
          calc.retirementFunds > 0 ? calc.retirementFunds.toString() : '';
      _rentalController.text =
          calc.rentalIncome > 0 ? calc.rentalIncome.toString() : '';
      _produceController.text =
          calc.agriculturalProduce > 0 ? calc.agriculturalProduce.toString() : '';
      _livestockController.text =
          calc.livestockValue > 0 ? calc.livestockValue.toString() : '';
      _otherController.text =
          calc.otherZakatable > 0 ? calc.otherZakatable.toString() : '';
      _loansController.text =
          calc.payableLoans > 0 ? calc.payableLoans.toString() : '';
      _billsController.text =
          calc.outstandingBills > 0 ? calc.outstandingBills.toString() : '';
      _nisabMethod = calc.nisabMethod;
      _goldExempt = calc.goldExempt;
      _ushrRate = calc.ushrRate;
      _calculation = calc;
      _showResults = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = Provider.of<AppProvider>(context);
    return Scaffold(
      appBar: AppBar(
          title: Text('calculate'.tr(context)),
          backgroundColor: Colors.teal,
          actions: [
            IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'clear_form'.tr(context),
                onPressed: _clearForm)
          ]),
      body: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16.0),
          child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionHeader('assets_section'.tr(context)),
                  _buildUnitSelector(context),
                  _buildTextField(_cashController, 'cash_in_hand'.tr(context),
                      Icons.money),

                  _buildSectionHeader(_weightSectionLabel(context, 'gold')),
                  _buildPurityDropdown(
                    label: 'gold_purity'.tr(context),
                    value: _goldPurity,
                    items: [
                      DropdownMenuItem(
                          value: 1.0, child: Text('karat_24'.tr(context))),
                      DropdownMenuItem(
                          value: 0.916, child: Text('karat_22'.tr(context))),
                      DropdownMenuItem(
                          value: 0.75, child: Text('karat_18'.tr(context))),
                      DropdownMenuItem(
                          value: 0.585, child: Text('karat_14'.tr(context))),
                    ],
                    onChanged: (val) => setState(() => _goldPurity = val!),
                  ),
                  _buildTextField(
                      _goldController,
                      _weightFieldLabel(context, 'gold'),
                      Icons.star,
                      _unitIsTola ? 'tola'.tr(context) : 'enter_weight'.tr(context)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.diamond, color: Colors.teal),
                    title: Text('personal_jewelry'.tr(context)),
                    subtitle: Text('personal_jewelry_help'.tr(context),
                        style: const TextStyle(fontSize: 11)),
                    value: _goldExempt,
                    onChanged: (value) {
                      setState(() => _goldExempt = value);
                      Provider.of<AppProvider>(context, listen: false)
                          .setJewelryExempt(value);
                    },
                  ),

                  _buildSectionHeader(_weightSectionLabel(context, 'silver')),
                  _buildPurityDropdown(
                    label: 'silver_purity'.tr(context),
                    value: _silverPurity,
                    items: [
                      DropdownMenuItem(
                          value: 1.0, child: Text('purity_99'.tr(context))),
                      DropdownMenuItem(
                          value: 0.925, child: Text('purity_92'.tr(context))),
                    ],
                    onChanged: (val) => setState(() => _silverPurity = val!),
                  ),
                  _buildTextField(
                      _silverController,
                      _weightFieldLabel(context, 'silver'),
                      Icons.circle,
                      _unitIsTola ? 'tola'.tr(context) : 'enter_weight'.tr(context)),

                  _buildSectionHeader('other_zakatable'.tr(context)),
                  _buildTextField(_businessController,
                      'business_assets'.tr(context), Icons.business),
                  _buildTextField(_propertiesController,
                      'investment_properties'.tr(context), Icons.home_work),
                  _buildTextField(_sharesController,
                      'shares_securities'.tr(context), Icons.trending_up),
                  _buildTextField(_receivableController,
                      'receivable_loans'.tr(context), Icons.account_balance_wallet),
                  _buildTextField(_cryptoController, 'crypto'.tr(context),
                      Icons.currency_bitcoin),
                  _buildTextField(_retirementController,
                      'retirement_funds'.tr(context), Icons.savings),
                  _buildTextField(_rentalController, 'rental_income'.tr(context),
                      Icons.apartment),
                  _buildTextField(_livestockController,
                      'livestock_value'.tr(context), Icons.pets),
                  _buildTextField(_produceController,
                      'agricultural_produce'.tr(context), Icons.agriculture),
                  _buildUshrDropdown(context),
                  _buildTextField(_otherController,
                      'other_zakatable'.tr(context), Icons.add_circle_outline),

                  const SizedBox(height: 8),
                  _buildNisabSelector(context),
                  const SizedBox(height: 16),
                  _buildSectionHeader('liabilities_section'.tr(context)),
                  _buildTextField(
                      _loansController, 'payable_loans'.tr(context), Icons.payment),
                  _buildTextField(
                      _billsController, 'outstanding_bills'.tr(context), Icons.receipt_long),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed:
                        provider.metalRates == null ? null : _calculateZakat,
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.teal,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: Text('calculate'.tr(context),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                  ),
                  if (_showResults && _calculation != null) ...[
                    const SizedBox(height: 32),
                    _buildResultsSection(),
                  ],
                ],
              ))),
    );
  }

  Widget _buildSectionHeader(String title) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)));

  Widget _buildUnitSelector(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, label: Text('grams_unit'.tr(context))),
          ButtonSegment(value: true, label: Text('tola_unit'.tr(context))),
        ],
        selected: {_unitIsTola},
        onSelectionChanged: (value) =>
            setState(() => _unitIsTola = value.first),
      ),
    );
  }

  String _unitLabel(BuildContext context) =>
      _unitIsTola ? 'tola_unit'.tr(context) : 'grams_unit'.tr(context);

  String _weightSectionLabel(BuildContext context, String metalKey) =>
      '${metalKey.tr(context)} (${_unitLabel(context)})';

  String _weightFieldLabel(BuildContext context, String metalKey) =>
      '${metalKey.tr(context)} (${_unitLabel(context)})';

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon, [String? hint]) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,4}'))
          ],
          decoration: InputDecoration(
              labelText: label,
              hintText: hint ?? 'enter_amount'.tr(context),
              prefixIcon: Icon(icon, color: Colors.teal),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2))),
        ));
  }

  Widget _buildPurityDropdown(
      {required String label,
      required double value,
      required List<DropdownMenuItem<double>> items,
      required ValueChanged<double?> onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<double>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.verified, color: Colors.teal),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildUshrDropdown(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<double>(
        initialValue: _ushrRate,
        decoration: InputDecoration(
          labelText: 'ushr_rate'.tr(context),
          prefixIcon: const Icon(Icons.grass, color: Colors.teal),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items: [
          DropdownMenuItem(value: 0.0, child: Text('ushr_none'.tr(context))),
          DropdownMenuItem(value: 0.05, child: Text('ushr_5'.tr(context))),
          DropdownMenuItem(value: 0.10, child: Text('ushr_10'.tr(context))),
        ],
        onChanged: (value) => setState(() => _ushrRate = value!),
      ),
    );
  }

  Widget _buildNisabSelector(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: DropdownButtonFormField<String>(
          initialValue: _nisabMethod,
          decoration: InputDecoration(
            labelText: 'nisab_method'.tr(context),
            prefixIcon: const Icon(Icons.balance, color: Colors.teal),
            border: InputBorder.none,
          ),
          items: [
            DropdownMenuItem(
                value: 'silver',
                child: Text('nisab_silver'.tr(context),
                    overflow: TextOverflow.ellipsis)),
            DropdownMenuItem(
                value: 'gold', child: Text('nisab_gold'.tr(context))),
          ],
          onChanged: (value) {
            final method = value ?? 'silver';
            setState(() => _nisabMethod = method);
            Provider.of<AppProvider>(context, listen: false)
                .setNisabMethod(method);
          },
        ),
      ),
    );
  }

  void _calculateZakat() {
    HapticFeedback.lightImpact();
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final metalRates = provider.metalRates!;
      final factor = _unitIsTola ? ZakatCalculation.gramsPerTola : 1.0;

      final calculation = ZakatCalculation(
        cashInHand: _parseDouble(_cashController.text),
        goldWeight: _parseDouble(_goldController.text) * factor,
        silverWeight: _parseDouble(_silverController.text) * factor,
        goldPurity: _goldPurity,
        silverPurity: _silverPurity,
        businessAssets: _parseDouble(_businessController.text),
        investmentProperties: _parseDouble(_propertiesController.text),
        sharesSecurities: _parseDouble(_sharesController.text),
        receivableLoans: _parseDouble(_receivableController.text),
        cryptocurrency: _parseDouble(_cryptoController.text),
        retirementFunds: _parseDouble(_retirementController.text),
        rentalIncome: _parseDouble(_rentalController.text),
        agriculturalProduce: _parseDouble(_produceController.text),
        livestockValue: _parseDouble(_livestockController.text),
        otherZakatable: _parseDouble(_otherController.text),
        payableLoans: _parseDouble(_loansController.text),
        outstandingBills: _parseDouble(_billsController.text),
        goldRatePerGram: metalRates.goldRatePerGram,
        silverRatePerGram: metalRates.silverRatePerGram,
        nisabMethod: _nisabMethod,
        goldExempt: _goldExempt,
        ushrRate: _ushrRate,
        location: provider.location ?? 'Not specified',
      );

      setState(() {
        _calculation = calculation;
        _showResults = true;
      });

      provider.saveCalculation(calculation);

      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  double _parseDouble(String text) => double.tryParse(text) ?? 0.0;

  void _clearForm() {
    _cashController.clear();
    _goldController.clear();
    _silverController.clear();
    _businessController.clear();
    _propertiesController.clear();
    _sharesController.clear();
    _receivableController.clear();
    _cryptoController.clear();
    _retirementController.clear();
    _rentalController.clear();
    _produceController.clear();
    _livestockController.clear();
    _otherController.clear();
    _loansController.clear();
    _billsController.clear();
    setState(() {
      _showResults = false;
      _calculation = null;
    });
  }

  Widget _buildResultsSection() {
    final calc = _calculation!;
    final nisabLabel = calc.nisabMethod == 'gold'
        ? 'based_on_gold'.tr(context)
        : 'based_on_silver'.tr(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            gradient: LinearGradient(colors: calc.isEligible
                ? [Colors.green, Colors.lightGreen]
                : [Colors.orange, Colors.orangeAccent]),
            borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Icon(calc.isEligible ? Icons.check_circle : Icons.info,
              color: Colors.white, size: 48),
          const SizedBox(height: 12),
          Text(calc.isEligible ? 'eligible'.tr(context) : 'not_eligible'.tr(context),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('${'total_due'.tr(context)}: ${formatCurrency(context, calc.totalDue)}',
              style: const TextStyle(color: Colors.white, fontSize: 20)),
          if (calc.ushrDue > 0) ...[
            const SizedBox(height: 4),
            Text(
                '${'zakat_2_5'.tr(context)}: ${formatCurrency(context, calc.zakatDue)} • ${'ushr'.tr(context)}: ${formatCurrency(context, calc.ushrDue)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
          const SizedBox(height: 8),
          _buildRateSourceBadge(context, Provider.of<AppProvider>(context, listen: false)),
        ]),
      ),
      const SizedBox(height: 24),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('calculation_breakdown'.tr(context),
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            _buildBreakdownRow('total_assets'.tr(context), calc.totalAssets),
            _buildBreakdownRow('total_liabilities'.tr(context), calc.totalLiabilities),
            const Divider(),
            _buildBreakdownRow('net_zakatable_wealth'.tr(context),
                calc.netZakatableWealth, true, Colors.teal),
            _buildBreakdownRow('nisab_threshold'.tr(context), calc.nisabThreshold),
            Text(nisabLabel,
                style: TextStyle(
                    fontSize: 11, color: Colors.grey[600])),
            const Divider(),
            if (calc.isEligible)
              _buildBreakdownRow('zakat_due'.tr(context), calc.zakatDue, true,
                  Colors.teal),
            if (calc.ushrDue > 0)
              _buildBreakdownRow('ushr'.tr(context), calc.ushrDue, true,
                  Colors.orange),
            if (calc.zakatDue > 0 || calc.ushrDue > 0) const Divider(),
            if (calc.zakatDue > 0 || calc.ushrDue > 0)
              _buildBreakdownRow('total_due'.tr(context), calc.totalDue, true,
                  Colors.green),
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('explain_calculation'.tr(context),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.teal)),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('explain_body'.tr(context),
                      style: const TextStyle(fontSize: 12, height: 1.6)),
                ),
              ],
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _buildBreakdownRow(String label, double value,
      [bool isBold = false, Color? color]) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: Text(label,
                      style: TextStyle(
                          fontWeight:
                              isBold ? FontWeight.bold : FontWeight.normal,
                          fontSize: isBold ? 16 : 14))),
              Text(formatCurrency(context, value),
                  style: TextStyle(
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                      fontSize: isBold ? 16 : 14,
                      color: color))
            ]));
  }

  Widget _buildRateSourceBadge(BuildContext context, AppProvider provider) {
    String label;
    Color color;

    if (provider.useManualRates) {
      label = 'manual_rates_used'.tr(context);
      color = Colors.white;
    } else if (provider.metalRates?.isOffline ?? true) {
      label = 'offline_rates_used'.tr(context);
      color = Colors.white70;
    } else {
      label = 'live_rates_used'.tr(context);
      color = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _cashController.dispose();
    _goldController.dispose();
    _silverController.dispose();
    _businessController.dispose();
    _propertiesController.dispose();
    _sharesController.dispose();
    _receivableController.dispose();
    _cryptoController.dispose();
    _retirementController.dispose();
    _rentalController.dispose();
    _produceController.dispose();
    _livestockController.dispose();
    _otherController.dispose();
    _loansController.dispose();
    _billsController.dispose();
    super.dispose();
  }
}
