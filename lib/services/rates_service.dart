import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/metal_rates.dart';
import 'storage_service.dart';

class RatesService {
  final StorageService _storageService = StorageService();

  // API Key for goldapi.io
  static const String _goldApiKey = 'goldapi-11ff6apsmlrweov3-io';

  // ─── Offline Fallback Rates (Realistic 2024/2025) ──────────────────────────
  static const Map<String, Map<String, double>> offlineRates = {
    'INR': {'gold': 7800.0, 'silver': 95.0},
    'USD': {'gold': 85.0, 'silver': 1.05},
    'GBP': {'gold': 65.0, 'silver': 0.82},
    'SAR': {'gold': 310.0, 'silver': 3.90},
    'PKR': {'gold': 24000.0, 'silver': 300.0},
    'AED': {'gold': 315.0, 'silver': 3.85},
    'BDT': {'gold': 9500.0, 'silver': 120.0},
    'MYR': {'gold': 375.0, 'silver': 4.6},
    'IDR': {'gold': 1250000.0, 'silver': 15000.0},
    'CAD': {'gold': 110.0, 'silver': 1.35},
    'QAR': {'gold': 292.0, 'silver': 3.58},
    'KWD': {'gold': 24.5, 'silver': 0.30},
    'BHD': {'gold': 30.1, 'silver': 0.37},
    'OMR': {'gold': 30.8, 'silver': 0.38},
  };

  // Indian Gold/Silver Retail Premiums (Duty + GST + Local Markup)
  static const double goldRetailPremiumINR = 1.18;   // ~18% premium
  static const double silverRetailPremiumINR = 1.22; // ~22% premium

  static const Map<String, double> indiaCityGoldAdjustment = {
    'mumbai': 0.0,
    'pune': -0.002,
    'nagpur': -0.003,
    'nashik': -0.003,
    'aurangabad': -0.003,
    'delhi': -0.005,
    'new delhi': -0.005,
    'gurgaon': -0.005,
    'gurugram': -0.005,
    'noida': -0.005,
    'faridabad': -0.005,
    'chennai': 0.005,
    'coimbatore': 0.005,
    'madurai': 0.005,
    'salem': 0.004,
    'bangalore': -0.002,
    'bengaluru': -0.002,
    'mysore': -0.003,
    'mysuru': -0.003,
    'kolkata': -0.004,
    'calcutta': -0.004,
    'hyderabad': 0.003,
    'vijayawada': 0.003,
    'visakhapatnam': 0.004,
    'vizag': 0.004,
    'kochi': 0.006,
    'cochin': 0.006,
    'thiruvananthapuram': 0.007,
    'trivandrum': 0.007,
    'calicut': 0.006,
    'kozhikode': 0.006,
    'ahmedabad': -0.003,
    'surat': -0.003,
    'vadodara': -0.003,
    'rajkot': -0.004,
    'jaipur': -0.004,
    'jodhpur': -0.004,
    'udaipur': -0.004,
    'lucknow': -0.004,
    'kanpur': -0.005,
    'varanasi': -0.004,
    'agra': -0.005,
    'allahabad': -0.004,
    'prayagraj': -0.004,
    'chandigarh': -0.006,
    'amritsar': -0.006,
    'ludhiana': -0.006,
    'bhopal': -0.004,
    'indore': -0.003,
  };

  // ─── Fetch Current Rates ────────────────────────────────────────────────────
  Future<MetalRates> fetchCurrentRates({
    String currency = 'INR',
    String? cityName,
  }) async {
    try {
      // Fetch Gold
      final goldData = await _fetchFromGoldApi('XAU', currency);
      
      // Delay to avoid 429 Too Many Requests on free tier
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Fetch Silver
      final silverData = await _fetchFromGoldApi('XAG', currency);

      if (goldData != null && silverData != null) {
        double goldPrice = _extractPrice(goldData, currency);
        double silverPrice = _extractPrice(silverData, currency);

        // Apply Retail Premiums
        if (currency == 'INR') {
          goldPrice *= goldRetailPremiumINR;
          silverPrice *= silverRetailPremiumINR;
        } else {
          goldPrice *= 1.05;
          silverPrice *= 1.10;
        }

        // Apply India city adjustment
        if (currency == 'INR' && cityName != null) {
          goldPrice *= (1 + getIndiaCityAdjustment(cityName));
        }

        final rates = MetalRates(
          goldRatePerGram: goldPrice,
          silverRatePerGram: silverPrice,
          currency: currency,
          location: cityName,
          isOffline: false,
        );
        await _storageService.saveMetalRates(rates);
        return rates;
      } else {
        throw Exception("API returned null for one or more metals");
      }
    } catch (e) {
      debugPrint("RatesService: Live update failed ($e). Falling back to offline.");
      return _getOfflineRates(currency, cityName: cityName);
    }
  }

  double _extractPrice(Map<String, dynamic> data, String targetCurrency) {
    // Get the price per gram (24k) from the response
    double price = (data['price_gram_24k'] as num?)?.toDouble() ?? 
                   (data['price_gram_24K'] as num?)?.toDouble() ??
                   ((data['price'] as num).toDouble() / 31.1035);

    // Safety check: If API returned USD but we wanted something else (e.g. INR)
    String responseCurrency = data['currency']?.toString().toUpperCase() ?? 'USD';
    
    if (responseCurrency != targetCurrency.toUpperCase()) {
      debugPrint("Currency mismatch: Expected $targetCurrency but got $responseCurrency.");
    }

    return price;
  }

  Future<Map<String, dynamic>?> _fetchFromGoldApi(String symbol, String currency) async {
    try {
      final response = await http.get(
        Uri.parse('https://www.goldapi.io/api/$symbol/$currency'),
        headers: {
          'x-access-token': _goldApiKey,
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint("GoldAPI Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      debugPrint("GoldAPI Exception: $e");
    }
    return null;
  }

  double getIndiaCityAdjustment(String cityName) {
    final lower = cityName.toLowerCase();
    for (final entry in indiaCityGoldAdjustment.entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }
    return 0.0;
  }

  MetalRates _getOfflineRates(String currency, {String? cityName}) {
    final rates = offlineRates[currency] ?? offlineRates['USD']!;
    return MetalRates(
      goldRatePerGram: rates['gold']!,
      silverRatePerGram: rates['silver']!,
      currency: currency,
      location: cityName,
      isOffline: true,
      // Force an old date so the app tries to update again on next launch
      lastUpdated: DateTime.now().subtract(const Duration(days: 1)),
    );
  }

  Future<MetalRates> getCachedRates() async {
    final rates = await _storageService.getMetalRates();
    return rates ?? MetalRates.defaultRates();
  }

  String getCurrencyForLocation(String location) {
    final lower = location.toLowerCase();
    if (_isIndianCity(lower)) return 'INR';
    if (lower.contains('london') || lower.contains('uk')) return 'GBP';
    if (lower.contains('usa') || lower.contains('united states')) return 'USD';
    if (lower.contains('uae') || lower.contains('dubai')) return 'AED';
    if (lower.contains('saudi')) return 'SAR';
    if (lower.contains('pakistan')) return 'PKR';
    if (lower.contains('bangladesh')) return 'BDT';
    if (lower.contains('canada')) return 'CAD';
    if (lower.contains('malaysia')) return 'MYR';
    if (lower.contains('indonesia')) return 'IDR';
    if (lower.contains('egypt')) return 'EGP';
    if (lower.contains('qatar')) return 'QAR';
    if (lower.contains('kuwait')) return 'KWD';
    if (lower.contains('bahrain')) return 'BHD';
    if (lower.contains('oman')) return 'OMR';
    if (lower.contains('australia')) return 'AUD';
    if (lower.contains('singapore')) return 'SGD';
    if (lower.contains('turkey')) return 'TRY';
    if (lower.contains('europe')) return 'EUR';
    return 'USD';
  }

  bool _isIndianCity(String lower) {
    const indianKeywords = ['mumbai', 'delhi', 'bangalore', 'chennai', 'india'];
    return indianKeywords.any((kw) => lower.contains(kw));
  }

  String getCurrencyForCountry(String countryCode) {
    switch (countryCode.toUpperCase()) {
      case 'IN': return 'INR';
      case 'US': return 'USD';
      case 'CA': return 'CAD';
      case 'GB': return 'GBP';
      case 'SA': return 'SAR';
      case 'PK': return 'PKR';
      case 'BD': return 'BDT';
      case 'AE': return 'AED';
      case 'KW': return 'KWD';
      case 'QA': return 'QAR';
      case 'BH': return 'BHD';
      case 'OM': return 'OMR';
      case 'AU': return 'AUD';
      case 'MY': return 'MYR';
      case 'ID': return 'IDR';
      case 'SG': return 'SGD';
      case 'TR': return 'TRY';
      case 'EG': return 'EGP';
      case 'EU':
      case 'DE':
      case 'FR':
      case 'IT': return 'EUR';
      default: return 'USD';
    }
  }

  MetalRates getLatestOfflineRates({String currency = 'INR'}) {
    return _getOfflineRates(currency);
  }
}