import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';

String currencyCodeOf(BuildContext context) {
  final provider = Provider.of<AppProvider>(context, listen: false);
  return provider.metalRates?.currency ?? 'INR';
}

String formatCurrency(BuildContext context, double amount) {
  final formatter = NumberFormat.decimalPattern('en_IN');
  formatter.maximumFractionDigits = 2;
  formatter.minimumFractionDigits = 2;
  return '${formatter.format(amount)} ${currencyCodeOf(context)}';
}

String formatPlainNumber(double number, {int decimalPlaces = 2}) {
  final formatter = NumberFormat.decimalPattern('en_IN');
  if (number == number.truncate()) {
    return formatter.format(number);
  }
  formatter.maximumFractionDigits = decimalPlaces;
  formatter.minimumFractionDigits = decimalPlaces;
  return formatter.format(number);
}

String formatShortDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String formatLongDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(date);
