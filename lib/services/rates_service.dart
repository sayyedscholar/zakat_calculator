import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/metal_rates.dart';
import 'storage_service.dart';

class RatesService {
  final StorageService _storageService = StorageService();

  // ─── Data Sources ───────────────────────────────────────────────────────────
  // IBJA (via api.dharun.dev): India's official bullion benchmark, published
  // twice a day (AM/PM) by the India Bullion and Jewellers Association. This is
  // the domestic source Google/Goodreturns are built on, so it tracks them far
  // better than converting an international spot price. Free, no API key, CORS *.
  static const String _ibjaBase = 'https://api.dharun.dev/v1/bullion';
  // gold-api.com: free, no API key, no rate limit, CORS enabled.
  // It returns the spot price per troy ounce in the requested currency.
  static const String _goldApiBase = 'https://api.gold-api.com/price';
  static const String _fxBase = 'https://open.er-api.com/v6/latest/USD';
  static const double _troyOunceGrams = 31.1035;

  // ─── Offline Fallback Rates (calibrated: 9 December 2026) ───────────────────
  // INR values track the Indian retail benchmark (Goodreturns):
  //   24K gold ₹13,102/g, 999 silver ₹170/g.
  // Other currencies are international spot + local retail markup.
  static const Map<String, Map<String, double>> offlineRates = {
    'INR': {'gold': 13102.0, 'silver': 170.0},
    'USD': {'gold': 127.54, 'silver': 1.61},
    'GBP': {'gold': 98.06, 'silver': 1.24},
    'SAR': {'gold': 478.27, 'silver': 6.05},
    'PKR': {'gold': 35269.8, 'silver': 445.9},
    'AED': {'gold': 468.38, 'silver': 5.92},
    'BDT': {'gold': 15906.5, 'silver': 201.10},
    'MYR': {'gold': 528.5, 'silver': 6.68},
    'IDR': {'gold': 2342600.0, 'silver': 29620.0},
    'CAD': {'gold': 181.76, 'silver': 2.30},
    'QAR': {'gold': 464.25, 'silver': 5.87},
    'KWD': {'gold': 39.37, 'silver': 0.50},
    'BHD': {'gold': 47.95, 'silver': 0.61},
    'OMR': {'gold': 49.04, 'silver': 0.62},
    'AUD': {'gold': 194.00, 'silver': 2.45},
    'SGD': {'gold': 164.93, 'silver': 2.09},
    'TRY': {'gold': 6514.7, 'silver': 82.37},
    'EGP': {'gold': 6884.3, 'silver': 87.03},
    'EUR': {'gold': 117.43, 'silver': 1.48},
  };

  // IBJA publishes the pure benchmark (no GST, no making charges). The retail
  // figure Goodreturns/Google shows sits a stable margin above it. These factors
  // were calibrated on 9 Dec 2026: IBJA gold ₹12,870/g and silver ₹155.65/g
  // correspond to the retail ₹13,102/g and ₹170/g people see on Google.
  static const double _indiaGoldMarkupFromIBJA = 1.018;
  static const double _indiaSilverMarkupFromIBJA = 1.092;

  // Retail markup applied on top of the international spot price. Used only
  // when the IBJA/domestic feed is unavailable.
  // India: import duty + GST + local dealer premium (calibrated to Goodreturns,
  // which is the source Google usually shows for "gold rate today").
  // Other countries: a modest jewellery/coin premium over spot.
  static const double _goldRetailPremiumINR = 1.17;
  static const double _silverRetailPremiumINR = 1.26;
  static const double _goldRetailPremium = 1.05;
  static const double _silverRetailPremium = 1.10;

  // City-level adjustments are small (state taxes/local levies). Gold only;
  // Indian silver is treated as a single national rate.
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
      final live = await _fetchLiveRates(currency, cityName: cityName);
      if (live != null) {
        await _storageService.saveMetalRates(live);
        return live;
      }
    } catch (e) {
      debugPrint('RatesService: live update failed ($e). Using saved rates.');
    }
    return _cachedOrDefault(currency, cityName: cityName);
  }

  // When the network is unavailable, keep showing the last live rates we
  // fetched instead of replacing them with the static fallback values.
  Future<MetalRates> _cachedOrDefault(
    String currency, {
    String? cityName,
  }) async {
    try {
      final cached = await _storageService.getMetalRates();
      if (cached != null &&
          !cached.isOffline &&
          cached.goldRatePerGram > 0 &&
          cached.silverRatePerGram > 0 &&
          cached.currency.toUpperCase() == currency.toUpperCase()) {
        return cached.copyWith(
          isCached: true,
          location: cityName ?? cached.location,
        );
      }
    } catch (_) {
      // Fall through to the static fallback.
    }
    return _getOfflineRates(currency, cityName: cityName);
  }

  Future<MetalRates?> _fetchLiveRates(
    String currency, {
    String? cityName,
  }) async {
    final target = currency.toUpperCase();

    // India: use the domestic IBJA benchmark first. It already includes import
    // duty and local market conditions, so it matches Goodreturns/Google much
    // more closely than converting an international spot price.
    if (target == 'INR') {
      final ibja = await _fetchIBJARates();
      if (ibja != null) {
        var goldPerGram = ibja['gold']! * _indiaGoldMarkupFromIBJA;
        final silverPerGram = ibja['silver']! * _indiaSilverMarkupFromIBJA;
        if (cityName != null) {
          goldPerGram *= 1 + getIndiaCityAdjustment(cityName);
        }
        if (_isPlausible(goldPerGram, silverPerGram, target)) {
          return MetalRates(
            goldRatePerGram: goldPerGram,
            silverRatePerGram: silverPerGram,
            currency: target,
            location: cityName,
            isOffline: false,
          );
        }
      }
      // Fall through to the spot-based calculation if IBJA is unavailable.
    }

    final gold = await _fetchSpot('XAU', target);
    final silver = await _fetchSpot('XAG', target);

    double? goldPerGram;
    double? silverPerGram;

    if (gold != null &&
        silver != null &&
        gold.currency == target &&
        silver.currency == target) {
      goldPerGram = gold.perGram;
      silverPerGram = silver.perGram;
    } else {
      // gold-api.com only quotes ~19 currencies directly. For the rest, get
      // the USD spot price and convert with a free FX endpoint.
      final goldUsd = gold?.currency == 'USD'
          ? gold
          : await _fetchSpot('XAU', 'USD');
      final silverUsd = silver?.currency == 'USD'
          ? silver
          : await _fetchSpot('XAG', 'USD');
      if (goldUsd == null || silverUsd == null) return null;

      final fx = await _fetchUsdRate(target);
      if (fx == null) return null;

      goldPerGram = goldUsd.perGram * fx;
      silverPerGram = silverUsd.perGram * fx;
    }

    final isINR = target == 'INR';
    goldPerGram *= isINR ? _goldRetailPremiumINR : _goldRetailPremium;
    silverPerGram *= isINR ? _silverRetailPremiumINR : _silverRetailPremium;

    // Reject obviously wrong data (e.g. API returns USD when INR was asked for)
    if (!_isPlausible(goldPerGram, silverPerGram, target)) {
      debugPrint(
        'RatesService: rejected implausible rates for $target '
        '(gold=$goldPerGram, silver=$silverPerGram)',
      );
      return null;
    }

    if (isINR && cityName != null) {
      goldPerGram *= 1 + getIndiaCityAdjustment(cityName);
    }

    return MetalRates(
      goldRatePerGram: goldPerGram,
      silverRatePerGram: silverPerGram,
      currency: target,
      location: cityName,
      isOffline: false,
    );
  }

  // Reads the latest IBJA 999 gold and 999 silver per-gram rate. IBJA publishes
  // an AM and a PM session; we always prefer PM (the day's closing benchmark).
  Future<Map<String, double>?> _fetchIBJARates() async {
    try {
      final response = await http
          .get(Uri.parse(_ibjaBase))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        debugPrint('IBJA ${response.statusCode}: ${response.body}');
        return null;
      }

      final data = json.decode(response.body);
      if (data is! Map) return null;
      final inner = data['data'];
      final rates = inner is Map ? inner['rates'] : null;
      if (rates is! List) return null;

      double? gold;
      double? silver;
      var goldRank = -1;
      var silverRank = -1;

      for (final entry in rates) {
        if (entry is! Map) continue;
        final metal = entry['metal']?.toString().toLowerCase();
        final purity = entry['purity']?.toString();
        final perGram = (entry['perGram'] as num?)?.toDouble();
        if (perGram == null || perGram <= 0 || purity != '999') continue;

        // PM should win over AM regardless of list order.
        final rank = entry['session']?.toString().toUpperCase() == 'PM' ? 1 : 0;
        if (metal == 'gold' && rank >= goldRank) {
          gold = perGram;
          goldRank = rank;
        } else if (metal == 'silver' && rank >= silverRank) {
          silver = perGram;
          silverRank = rank;
        }
      }

      if (gold == null || silver == null) return null;
      return {'gold': gold, 'silver': silver};
    } catch (e) {
      debugPrint('IBJA fetch failed: $e');
      return null;
    }
  }

  Future<_SpotPrice?> _fetchSpot(String symbol, String currency) async {
    try {
      final response = await http
          .get(Uri.parse('$_goldApiBase/$symbol/${currency.toUpperCase()}'))
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        debugPrint('gold-api.com ${response.statusCode}: ${response.body}');
        return null;
      }

      final data = json.decode(response.body);
      if (data is! Map || data['error'] != null) return null;

      final pricePerOunce = (data['price'] as num?)?.toDouble();
      final responseCurrency = data['currency']?.toString().toUpperCase();
      if (pricePerOunce == null ||
          pricePerOunce <= 0 ||
          responseCurrency == null) {
        return null;
      }

      return _SpotPrice(pricePerOunce / _troyOunceGrams, responseCurrency);
    } catch (e) {
      debugPrint('gold-api.com exception: $e');
      return null;
    }
  }

  Future<double?> _fetchUsdRate(String currency) async {
    if (currency == 'USD') return 1.0;
    try {
      final response = await http
          .get(Uri.parse(_fxBase))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final rates = data['rates'];
      if (rates is Map) {
        return (rates[currency] as num?)?.toDouble();
      }
    } catch (e) {
      debugPrint('exchange rate exception: $e');
    }
    return null;
  }

  bool _isPlausible(double gold, double silver, String currency) {
    final reference = offlineRates[currency] ?? offlineRates['USD']!;
    return gold > reference['gold']! * 0.5 &&
        gold < reference['gold']! * 2.0 &&
        silver > reference['silver']! * 0.5 &&
        silver < reference['silver']! * 2.0;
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
    if (lower.contains('india')) return true;
    return indiaCityGoldAdjustment.keys.any((city) => lower.contains(city));
  }

  String getCurrencyForCountry(String countryCode) {
    switch (countryCode.toUpperCase()) {
      case 'IN':
        return 'INR';
      case 'US':
        return 'USD';
      case 'CA':
        return 'CAD';
      case 'GB':
        return 'GBP';
      case 'SA':
        return 'SAR';
      case 'PK':
        return 'PKR';
      case 'BD':
        return 'BDT';
      case 'AE':
        return 'AED';
      case 'KW':
        return 'KWD';
      case 'QA':
        return 'QAR';
      case 'BH':
        return 'BHD';
      case 'OM':
        return 'OMR';
      case 'AU':
        return 'AUD';
      case 'MY':
        return 'MYR';
      case 'ID':
        return 'IDR';
      case 'SG':
        return 'SGD';
      case 'TR':
        return 'TRY';
      case 'EG':
        return 'EGP';
      case 'EU':
      case 'DE':
      case 'FR':
      case 'IT':
        return 'EUR';
      default:
        return 'USD';
    }
  }

  MetalRates getLatestOfflineRates({String currency = 'INR'}) {
    return _getOfflineRates(currency);
  }
}

class _SpotPrice {
  final double perGram;
  final String currency;

  const _SpotPrice(this.perGram, this.currency);
}
