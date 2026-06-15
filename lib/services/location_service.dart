import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class LocationService {
  /// Fetch location suggestions from Nominatim (OpenStreetMap)
  Future<List<Map<String, dynamic>>> fetchLocationSuggestions(String query) async {
    if (query.length < 3) return [];

    try {
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=$query&format=json&addressdetails=1&limit=5');
      
      final response = await http.get(url, headers: {
        'Accept-Language': 'en',
        'User-Agent': 'ZakatCalculatorApp/1.0',
      }).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) {
          final address = item['address'] as Map<String, dynamic>;
          final cityName = address['city'] ?? address['town'] ?? address['village'] ?? address['municipality'] ?? address['state'];
          final countryName = address['country'];
          final displayName = cityName != null ? '$cityName, $countryName' : item['display_name'];

          return {
            'display_name': displayName,
            'country_code': address['country_code']?.toString().toUpperCase(),
            'lat': item['lat'],
            'lon': item['lon'],
          };
        }).toList();
      }
    } catch (e) {
      debugPrint("LocationService: Suggestion error: $e");
    }
    return [];
  }

  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    if (permission == LocationPermission.deniedForever) return null;

    try {
      // First try to get the last known position (very fast)
      Position? lastKnown = await Geolocator.getLastKnownPosition();
      
      // Then try to get current position with high accuracy
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      ).onError((error, stackTrace) {
        if (lastKnown != null) return lastKnown;
        throw error!;
      });
    } catch (e) {
      debugPrint("LocationService: GPS Error: $e");
      return await Geolocator.getLastKnownPosition();
    }
  }

  Future<String?> getLocationName(Position position) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 10));

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks[0];
        final List<String> parts = [];
        
        if (place.locality != null && place.locality!.isNotEmpty) {
          parts.add(place.locality!);
        } else if (place.subAdministrativeArea != null && place.subAdministrativeArea!.isNotEmpty) {
          parts.add(place.subAdministrativeArea!);
        }
        
        if (place.country != null && place.country!.isNotEmpty) {
          parts.add(place.country!);
        }

        return parts.isNotEmpty ? parts.join(', ') : "Unknown Location";
      }
    } catch (e) {
      debugPrint("LocationService: Reverse geocode error: $e");
    }
    return null;
  }

  Future<String?> getCountryCode(Position position) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 5));
      if (placemarks.isNotEmpty) return placemarks[0].isoCountryCode;
    } catch (_) {}
    return null;
  }

  Future<Map<String, String?>> autoDetectLocation() async {
    try {
      final position = await getCurrentPosition();
      if (position != null) {
        final locationName = await getLocationName(position);
        final countryCode = await getCountryCode(position);
        return {
          'location': locationName,
          'countryCode': countryCode,
        };
      }
    } catch (e) {
      debugPrint("LocationService: Auto-detect failed: $e");
    }
    return {'location': null, 'countryCode': null};
  }
}