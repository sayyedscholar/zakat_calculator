import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/zakat_calculation.dart';
import '../models/metal_rates.dart';
import '../models/hawl_record.dart';
import '../models/rate_point.dart';
import '../services/storage_service.dart';
import '../services/rates_service.dart';
import '../services/location_service.dart';

class AppProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final RatesService _ratesService = RatesService();
  final LocationService _locationService = LocationService();

  Locale _locale = const Locale('en');
  String _themeModePreference = 'system';
  MetalRates? _metalRates;
  MetalRates? _manualRates;
  bool _useManualRates = false;
  String? _location;
  String? _countryCode;
  ZakatCalculation? _lastCalculation;
  List<ZakatCalculation> _savedCalculations = [];
  bool _isLoading = false;
  bool _notificationsEnabled = true;
  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  int _selectedIndex = 0;
  bool? _isFirstLaunchValue;
  bool _isInitialized = false;

  // Preferences & records
  String _nisabMethod = 'silver';
  bool _jewelryExempt = false;
  double _fontScale = 1.0;
  String? _pinHash;
  bool _isUnlocked = true;
  HawlRecord? _hawlRecord;
  List<RatePoint> _rateHistory = [];
  int _fitrHousehold = 1;
  String _fitrFood = 'wheat';
  double _fitrPrice = 0;
  double _sadaqahGoal = 0;

  Locale get locale => _locale;
  String get themeModePreference => _themeModePreference;
  bool get isDarkMode => _themeModePreference == 'dark';
  MetalRates? get metalRates => _useManualRates ? _manualRates : _metalRates;
  MetalRates? get liveRates => _metalRates;
  MetalRates? get manualRates => _manualRates;
  bool get useManualRates => _useManualRates;
  String? get location => _location;
  String? get countryCode => _countryCode;
  ZakatCalculation? get lastCalculation => _lastCalculation;
  List<ZakatCalculation> get savedCalculations => _savedCalculations;
  bool get isLoading => _isLoading;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isOnline => _isOnline;
  int get selectedIndex => _selectedIndex;
  bool? get isFirstLaunchValue => _isFirstLaunchValue;
  bool get isInitialized => _isInitialized;

  String get nisabMethod => _nisabMethod;
  bool get jewelryExempt => _jewelryExempt;
  double get fontScale => _fontScale;
  bool get hasPin => _pinHash != null;
  bool get isUnlocked => _isUnlocked;
  HawlRecord? get hawlRecord => _hawlRecord;
  List<RatePoint> get rateHistory => _rateHistory;
  int get fitrHousehold => _fitrHousehold;
  String get fitrFood => _fitrFood;
  double get fitrPrice => _fitrPrice;
  double get sadaqahGoal => _sadaqahGoal;

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      _isLoading = true;
      _isFirstLaunchValue = await _storageService.isFirstLaunch();
      _themeModePreference = await _storageService.getTheme();
      final savedLanguage = await _storageService.getLanguage();
      if (savedLanguage != null) _locale = Locale(savedLanguage);

      _isInitialized = true;

      try {
        final connectivityResult = await Connectivity().checkConnectivity();
        _isOnline = connectivityResult.any((r) => r != ConnectivityResult.none);
      } catch (_) {}

      _connectivitySubscription ??=
          Connectivity().onConnectivityChanged.listen((results) {
        final online = results.any((r) => r != ConnectivityResult.none);
        final wasOnline = _isOnline;
        _isOnline = online;
        notifyListeners();
        if (online && !wasOnline) updateMetalRates(silent: true);
      });

      notifyListeners();

      _useManualRates = await _storageService.getUseManualRates();
      _manualRates = await _storageService.getManualMetalRates();
      _metalRates = await _storageService.getMetalRates();

      // Keep the last live rates for offline use. Only replace them when there
      // is no saved live rate, or the saved value is an old static fallback.
      if (_metalRates == null || _metalRates!.isOffline) {
        _metalRates = _ratesService.getLatestOfflineRates(
          currency: _metalRates?.currency ?? 'INR',
        );
        await _storageService.saveMetalRates(_metalRates!);
      }

      _location = await _storageService.getLocation();
      _countryCode = await _storageService.getCountryCode();
      _lastCalculation = await _storageService.getLastCalculation();
      _savedCalculations = await _storageService.getSavedCalculations();
      _notificationsEnabled = await _storageService.getNotificationsEnabled();

      _nisabMethod = await _storageService.getNisabMethod();
      _jewelryExempt = await _storageService.getJewelryExempt();
      _fontScale = await _storageService.getFontScale();
      _pinHash = await _storageService.getPinHash();
      _isUnlocked = _pinHash == null;
      _hawlRecord = await _storageService.getHawlRecord();
      _rateHistory = await _storageService.getRateHistory();
      _fitrHousehold = await _storageService.getFitrHousehold();
      _fitrFood = await _storageService.getFitrFood();
      _fitrPrice = await _storageService.getFitrPrice();
      _sadaqahGoal = await _storageService.getSadaqahGoal();

      notifyListeners();
      _autoUpdateRatesIfOnline();
    } catch (e) {
      _isInitialized = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _autoUpdateRatesIfOnline() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      final online = connectivityResult.any((r) => r != ConnectivityResult.none);
      _isOnline = online;

      if (online) {
        if (_location == null && _countryCode == null) {
          await _trySilentLocationDetect();
        }
        final bool cacheStale = _metalRates == null ||
            DateTime.now().difference(_metalRates!.lastUpdated).inHours >= 8;

        if (cacheStale) await updateMetalRates(silent: true);
      } else {
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _trySilentLocationDetect() async {
    try {
      final locationData = await _locationService.autoDetectLocation();
      if (locationData['location'] != null) {
        _location = locationData['location'];
        _countryCode = locationData['countryCode'];
        await _storageService.saveLocation(_location!);
        if (_countryCode != null) {
          await _storageService.saveCountryCode(_countryCode!);
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> updateMetalRates({String? manualCurrency, bool silent = false}) async {
    try {
      if (!silent) {
        _isLoading = true;
        notifyListeners();
      }

      String currency = manualCurrency ?? _resolveCurrency();
      final cityName = _extractCityName(_location);

      final rates = await _ratesService.fetchCurrentRates(
        currency: currency,
        cityName: cityName,
      );
      _metalRates = rates;

      // Never replace a good cached live rate with a static fallback.
      if (!rates.isOffline && !rates.isCached) {
        await _storageService.saveMetalRates(rates);
        await _recordRatePoint(rates);
      }

      if (!silent) _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (!silent) _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _recordRatePoint(MetalRates rates) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final points = List<RatePoint>.from(_rateHistory);
    points.removeWhere((p) =>
        p.date.year == today.year &&
        p.date.month == today.month &&
        p.date.day == today.day);
    points.add(RatePoint(
      date: today,
      gold: rates.goldRatePerGram,
      silver: rates.silverRatePerGram,
    ));
    points.sort((a, b) => a.date.compareTo(b.date));
    if (points.length > 120) points.removeRange(0, points.length - 120);
    _rateHistory = points;
    await _storageService.saveRateHistory(points);
  }

  String _resolveCurrency() {
    if (_countryCode != null) {
      return _ratesService.getCurrencyForCountry(_countryCode!);
    }
    if (_location != null) {
      final c = _ratesService.getCurrencyForLocation(_location!);
      if (c != 'USD') return c;
    }
    try {
      final localeStr = Platform.localeName;
      final parts = localeStr.split('_');
      if (parts.length >= 2) {
        final c = _ratesService.getCurrencyForCountry(parts.last);
        if (c != 'USD') return c;
      }
    } catch (_) {}
    return 'INR';
  }

  String? _extractCityName(String? location) {
    if (location == null || location.isEmpty) return null;
    return location.split(',').first.trim();
  }

  Future<void> autoDetectLocation() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Clear existing manual location to avoid resolveCurrency conflicts
      _location = null;
      _countryCode = null;

      final locationData = await _locationService.autoDetectLocation();
      if (locationData['location'] != null) {
        _location = locationData['location'];
        _countryCode = locationData['countryCode'];
        await _storageService.saveLocation(_location!);
        if (_countryCode != null) {
          await _storageService.saveCountryCode(_countryCode!);
        }

        // Force update rates for the new detected location
        await updateMetalRates();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setLocation(String location, {String? countryCode}) async {
    _location = location;
    _countryCode = countryCode;
    await _storageService.saveLocation(location);
    if (countryCode != null) {
      await _storageService.saveCountryCode(countryCode);
    }
    await updateMetalRates();
    notifyListeners();
  }

  // ... Other methods (Language, Theme, Calculations)
  Future<void> changeLanguage(String languageCode) async {
    _locale = Locale(languageCode);
    await _storageService.saveLanguage(languageCode);
    notifyListeners();
  }

  Future<void> setThemeMode(String themeMode) async {
    _themeModePreference = themeMode;
    await _storageService.saveTheme(themeMode);
    notifyListeners();
  }

  void setSelectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  Future<void> setUseManualRates(bool useManual) async {
    _useManualRates = useManual;
    await _storageService.setUseManualRates(useManual);
    notifyListeners();
  }

  Future<void> setManualRates(double gold, double silver) async {
    final currency = _metalRates?.currency ?? 'INR';
    _manualRates = MetalRates(
      goldRatePerGram: gold,
      silverRatePerGram: silver,
      currency: currency,
      isOffline: false,
    );
    await _storageService.saveManualMetalRates(_manualRates!);
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> fetchLocationSuggestions(String query) async {
    return await _locationService.fetchLocationSuggestions(query);
  }

  Future<void> saveCalculation(ZakatCalculation calculation) async {
    _lastCalculation = calculation;
    await _storageService.saveLastCalculation(calculation);
    await _storageService.saveCalculation(calculation);
    _savedCalculations = await _storageService.getSavedCalculations();
    notifyListeners();
  }

  // ── Nisab / madhab ────────────────────────────────────────────────────────
  Future<void> setNisabMethod(String method) async {
    _nisabMethod = method;
    await _storageService.saveNisabMethod(method);
    notifyListeners();
  }

  Future<void> setJewelryExempt(bool exempt) async {
    _jewelryExempt = exempt;
    await _storageService.saveJewelryExempt(exempt);
    notifyListeners();
  }

  // ── Accessibility ─────────────────────────────────────────────────────────
  Future<void> setFontScale(double scale) async {
    _fontScale = scale;
    await _storageService.saveFontScale(scale);
    notifyListeners();
  }

  // ── App lock ──────────────────────────────────────────────────────────────
  static String hashPin(String pin) =>
      sha256.convert(utf8.encode('zakat::$pin')).toString();

  Future<void> setPin(String pin) async {
    _pinHash = hashPin(pin);
    _isUnlocked = true;
    await _storageService.savePinHash(_pinHash);
    notifyListeners();
  }

  Future<bool> verifyPin(String pin) async {
    final hash = _pinHash;
    if (hash == null) return true;
    return hash == hashPin(pin);
  }

  Future<void> removePin() async {
    _pinHash = null;
    _isUnlocked = true;
    await _storageService.savePinHash(null);
    notifyListeners();
  }

  bool unlock(String pin) {
    if (_pinHash == null) {
      _isUnlocked = true;
    } else {
      _isUnlocked = _pinHash == hashPin(pin);
    }
    notifyListeners();
    return _isUnlocked;
  }

  void lock() {
    if (_pinHash != null) {
      _isUnlocked = false;
      notifyListeners();
    }
  }

  // ── Hawl tracker ──────────────────────────────────────────────────────────
  Future<void> setHawl({required DateTime startDate, double wealth = 0, String note = ''}) async {
    _hawlRecord = HawlRecord(
      startDate: startDate,
      wealthAtStart: wealth,
      note: note,
    );
    await _storageService.saveHawlRecord(_hawlRecord);
    notifyListeners();
  }

  Future<void> clearHawl() async {
    _hawlRecord = null;
    await _storageService.saveHawlRecord(null);
    notifyListeners();
  }

  // ── Zakat al-Fitr / Ramadan ───────────────────────────────────────────────
  Future<void> setFitrHousehold(int count) async {
    _fitrHousehold = count < 1 ? 1 : count;
    await _storageService.saveFitrHousehold(_fitrHousehold);
    notifyListeners();
  }

  Future<void> setFitrFood(String food) async {
    _fitrFood = food;
    await _storageService.saveFitrFood(food);
    notifyListeners();
  }

  Future<void> setFitrPrice(double price) async {
    _fitrPrice = price < 0 ? 0 : price;
    await _storageService.saveFitrPrice(_fitrPrice);
    notifyListeners();
  }

  Future<void> setSadaqahGoal(double amount) async {
    _sadaqahGoal = amount < 0 ? 0 : amount;
    await _storageService.saveSadaqahGoal(_sadaqahGoal);
    notifyListeners();
  }

  /// Re-reads all persisted values (used after restoring a backup).
  Future<void> refreshFromStorage() async {
    _isInitialized = false;
    _isFirstLaunchValue = await _storageService.isFirstLaunch();
    _themeModePreference = await _storageService.getTheme();
    final savedLanguage = await _storageService.getLanguage();
    if (savedLanguage != null) _locale = Locale(savedLanguage);
    _useManualRates = await _storageService.getUseManualRates();
    _manualRates = await _storageService.getManualMetalRates();
    _metalRates = await _storageService.getMetalRates();
    _location = await _storageService.getLocation();
    _countryCode = await _storageService.getCountryCode();
    _lastCalculation = await _storageService.getLastCalculation();
    _savedCalculations = await _storageService.getSavedCalculations();
    _notificationsEnabled = await _storageService.getNotificationsEnabled();
    _nisabMethod = await _storageService.getNisabMethod();
    _jewelryExempt = await _storageService.getJewelryExempt();
    _fontScale = await _storageService.getFontScale();
    _pinHash = await _storageService.getPinHash();
    _isUnlocked = _pinHash == null;
    _hawlRecord = await _storageService.getHawlRecord();
    _rateHistory = await _storageService.getRateHistory();
    _fitrHousehold = await _storageService.getFitrHousehold();
    _fitrFood = await _storageService.getFitrFood();
    _fitrPrice = await _storageService.getFitrPrice();
    _sadaqahGoal = await _storageService.getSadaqahGoal();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await _storageService.clearAllData();
    _lastCalculation = null;
    _savedCalculations = [];
    _location = null;
    _countryCode = null;
    _isFirstLaunchValue = true;
    _hawlRecord = null;
    _rateHistory = [];
    _pinHash = null;
    _isUnlocked = true;
    _nisabMethod = 'silver';
    _jewelryExempt = false;
    _fontScale = 1.0;
    notifyListeners();
  }

  Future<void> toggleNotifications() async {
    _notificationsEnabled = !_notificationsEnabled;
    await _storageService.setNotificationsEnabled(_notificationsEnabled);
    notifyListeners();
  }

  Future<void> setFirstLaunchDone() async {
    _isFirstLaunchValue = false;
    await _storageService.setFirstLaunchDone();
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
