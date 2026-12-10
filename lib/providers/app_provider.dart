import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/zakat_calculation.dart';
import '../models/metal_rates.dart';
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
        if (_countryCode != null) await _storageService.saveCountryCode(_countryCode!);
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
        if (_countryCode != null) await _storageService.saveCountryCode(_countryCode!);
        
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
    if (countryCode != null) await _storageService.saveCountryCode(countryCode);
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

  Future<void> clearAllData() async {
    await _storageService.clearAllData();
    _lastCalculation = null;
    _savedCalculations = [];
    _location = null;
    _countryCode = null;
    _isFirstLaunchValue = true;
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