import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/zakat_calculation.dart';
import '../models/metal_rates.dart';
import '../models/hawl_record.dart';
import '../models/rate_point.dart';

class StorageService {
  static const String _languageKey = 'selected_language';
  static const String _themeKey = 'selected_theme';
  static const String _lastCalculationKey = 'last_calculation';
  static const String _savedCalculationsKey = 'saved_calculations';
  static const String _metalRatesKey = 'metal_rates';
  static const String _locationKey = 'saved_location';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _firstLaunchKey = 'first_launch';
  static const String _countryCodeKey = 'saved_country_code';
  static const String _useManualRatesKey = 'use_manual_rates';
  static const String _manualMetalRatesKey = 'manual_metal_rates';

  // New settings and records
  static const String _nisabMethodKey = 'nisab_method';
  static const String _jewelryExemptKey = 'jewelry_exempt';
  static const String _fontScaleKey = 'font_scale';
  static const String _appPinKey = 'app_pin_hash';
  static const String _hawlRecordKey = 'hawl_record';
  static const String _rateHistoryKey = 'rate_history';
  static const String _fitrHouseholdKey = 'fitr_household';
  static const String _fitrFoodKey = 'fitr_food';
  static const String _fitrPriceKey = 'fitr_price';
  static const String _sadaqahGoalKey = 'sadaqah_goal';

  Future<SharedPreferences> _getPrefs() async {
    return await SharedPreferences.getInstance();
  }

  Future<void> saveLanguage(String languageCode) async {
    final prefs = await _getPrefs();
    await prefs.setString(_languageKey, languageCode);
  }

  Future<String?> getLanguage() async {
    final prefs = await _getPrefs();
    return prefs.getString(_languageKey);
  }

  Future<void> saveTheme(String themeMode) async {
    final prefs = await _getPrefs();
    await prefs.setString(_themeKey, themeMode);
  }

  Future<String> getTheme() async {
    final prefs = await _getPrefs();
    return prefs.getString(_themeKey) ?? 'system';
  }

  Future<void> setFirstLaunchDone() async {
    final prefs = await _getPrefs();
    await prefs.setBool(_firstLaunchKey, false);
  }

  Future<bool> isFirstLaunch() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_firstLaunchKey) ?? true;
  }

  Future<void> saveLastCalculation(ZakatCalculation calculation) async {
    final prefs = await _getPrefs();
    await prefs.setString(_lastCalculationKey, json.encode(calculation.toJson()));
  }

  Future<ZakatCalculation?> getLastCalculation() async {
    final prefs = await _getPrefs();
    final String? jsonString = prefs.getString(_lastCalculationKey);
    if (jsonString != null) {
      return ZakatCalculation.fromJson(json.decode(jsonString));
    }
    return null;
  }

  Future<void> saveCalculation(ZakatCalculation calculation) async {
    final prefs = await _getPrefs();
    final List<String> savedCalculations =
        prefs.getStringList(_savedCalculationsKey) ?? [];

    savedCalculations.insert(0, json.encode(calculation.toJson()));

    if (savedCalculations.length > 10) {
      savedCalculations.removeLast();
    }

    await prefs.setStringList(_savedCalculationsKey, savedCalculations);
  }

  Future<List<ZakatCalculation>> getSavedCalculations() async {
    final prefs = await _getPrefs();
    final List<String> savedCalculations =
        prefs.getStringList(_savedCalculationsKey) ?? [];

    return savedCalculations
        .map((jsonString) => ZakatCalculation.fromJson(json.decode(jsonString)))
        .toList();
  }

  Future<void> saveMetalRates(MetalRates rates) async {
    final prefs = await _getPrefs();
    await prefs.setString(_metalRatesKey, json.encode(rates.toJson()));
  }

  Future<MetalRates?> getMetalRates() async {
    final prefs = await _getPrefs();
    final String? jsonString = prefs.getString(_metalRatesKey);
    if (jsonString != null) {
      return MetalRates.fromJson(json.decode(jsonString));
    }
    return null;
  }

  Future<void> saveLocation(String location) async {
    final prefs = await _getPrefs();
    await prefs.setString(_locationKey, location);
  }

  Future<String?> getLocation() async {
    final prefs = await _getPrefs();
    return prefs.getString(_locationKey);
  }

  Future<void> saveCountryCode(String code) async {
    final prefs = await _getPrefs();
    await prefs.setString(_countryCodeKey, code);
  }

  Future<String?> getCountryCode() async {
    final prefs = await _getPrefs();
    return prefs.getString(_countryCodeKey);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_notificationsKey, enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_notificationsKey) ?? true;
  }

  Future<void> setUseManualRates(bool enabled) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_useManualRatesKey, enabled);
  }

  Future<bool> getUseManualRates() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_useManualRatesKey) ?? false;
  }

  Future<void> saveManualMetalRates(MetalRates rates) async {
    final prefs = await _getPrefs();
    await prefs.setString(_manualMetalRatesKey, json.encode(rates.toJson()));
  }

  Future<MetalRates?> getManualMetalRates() async {
    final prefs = await _getPrefs();
    final String? jsonString = prefs.getString(_manualMetalRatesKey);
    if (jsonString != null) {
      return MetalRates.fromJson(json.decode(jsonString));
    }
    return null;
  }

  // ── Nisab / madhab preferences ────────────────────────────────────────────
  Future<void> saveNisabMethod(String method) async {
    final prefs = await _getPrefs();
    await prefs.setString(_nisabMethodKey, method);
  }

  Future<String> getNisabMethod() async {
    final prefs = await _getPrefs();
    return prefs.getString(_nisabMethodKey) ?? 'silver';
  }

  Future<void> saveJewelryExempt(bool exempt) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_jewelryExemptKey, exempt);
  }

  Future<bool> getJewelryExempt() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_jewelryExemptKey) ?? false;
  }

  // ── Accessibility ─────────────────────────────────────────────────────────
  Future<void> saveFontScale(double scale) async {
    final prefs = await _getPrefs();
    await prefs.setDouble(_fontScaleKey, scale);
  }

  Future<double> getFontScale() async {
    final prefs = await _getPrefs();
    return prefs.getDouble(_fontScaleKey) ?? 1.0;
  }

  // ── App lock ──────────────────────────────────────────────────────────────
  Future<void> savePinHash(String? hash) async {
    final prefs = await _getPrefs();
    if (hash == null) {
      await prefs.remove(_appPinKey);
    } else {
      await prefs.setString(_appPinKey, hash);
    }
  }

  Future<String?> getPinHash() async {
    final prefs = await _getPrefs();
    return prefs.getString(_appPinKey);
  }

  // ── Hawl tracker ──────────────────────────────────────────────────────────
  Future<void> saveHawlRecord(HawlRecord? record) async {
    final prefs = await _getPrefs();
    if (record == null) {
      await prefs.remove(_hawlRecordKey);
    } else {
      await prefs.setString(_hawlRecordKey, json.encode(record.toJson()));
    }
  }

  Future<HawlRecord?> getHawlRecord() async {
    final prefs = await _getPrefs();
    final String? jsonString = prefs.getString(_hawlRecordKey);
    if (jsonString != null) {
      return HawlRecord.fromJson(json.decode(jsonString));
    }
    return null;
  }

  // ── Rate history ──────────────────────────────────────────────────────────
  Future<void> saveRateHistory(List<RatePoint> points) async {
    final prefs = await _getPrefs();
    final encoded =
        points.map((point) => json.encode(point.toJson())).toList();
    await prefs.setStringList(_rateHistoryKey, encoded);
  }

  Future<List<RatePoint>> getRateHistory() async {
    final prefs = await _getPrefs();
    final encoded = prefs.getStringList(_rateHistoryKey) ?? [];
    return encoded
        .map((value) => RatePoint.fromJson(json.decode(value)))
        .toList();
  }

  // ── Zakat al-Fitr / Ramadan ───────────────────────────────────────────────
  Future<void> saveFitrHousehold(int count) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_fitrHouseholdKey, count);
  }

  Future<int> getFitrHousehold() async {
    final prefs = await _getPrefs();
    return prefs.getInt(_fitrHouseholdKey) ?? 1;
  }

  Future<void> saveFitrFood(String food) async {
    final prefs = await _getPrefs();
    await prefs.setString(_fitrFoodKey, food);
  }

  Future<String> getFitrFood() async {
    final prefs = await _getPrefs();
    return prefs.getString(_fitrFoodKey) ?? 'wheat';
  }

  Future<void> saveFitrPrice(double price) async {
    final prefs = await _getPrefs();
    await prefs.setDouble(_fitrPriceKey, price);
  }

  Future<double> getFitrPrice() async {
    final prefs = await _getPrefs();
    return prefs.getDouble(_fitrPriceKey) ?? 0;
  }

  Future<void> saveSadaqahGoal(double amount) async {
    final prefs = await _getPrefs();
    await prefs.setDouble(_sadaqahGoalKey, amount);
  }

  Future<double> getSadaqahGoal() async {
    final prefs = await _getPrefs();
    return prefs.getDouble(_sadaqahGoalKey) ?? 0;
  }

  Future<void> clearAllData() async {
    final prefs = await _getPrefs();
    await prefs.clear();
  }
}
