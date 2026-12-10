class MetalRates {
  final double goldRatePerGram;
  final double silverRatePerGram;
  final String currency;
  final DateTime lastUpdated;
  final String? location; // City/location this rate applies to
  final bool isOffline; // Whether these are live or fallback rates
  final bool isCached; // Showing the last saved live rate (offline)

  MetalRates({
    required this.goldRatePerGram,
    required this.silverRatePerGram,
    this.currency = 'INR',
    DateTime? lastUpdated,
    this.location,
    this.isOffline = false,
    this.isCached = false,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  MetalRates copyWith({
    double? goldRatePerGram,
    double? silverRatePerGram,
    String? currency,
    DateTime? lastUpdated,
    String? location,
    bool? isOffline,
    bool? isCached,
  }) {
    return MetalRates(
      goldRatePerGram: goldRatePerGram ?? this.goldRatePerGram,
      silverRatePerGram: silverRatePerGram ?? this.silverRatePerGram,
      currency: currency ?? this.currency,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      location: location ?? this.location,
      isOffline: isOffline ?? this.isOffline,
      isCached: isCached ?? this.isCached,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'goldRatePerGram': goldRatePerGram,
      'silverRatePerGram': silverRatePerGram,
      'currency': currency,
      'lastUpdated': lastUpdated.toIso8601String(),
      'location': location,
      'isOffline': isOffline,
      'isCached': isCached,
    };
  }

  factory MetalRates.fromJson(Map<String, dynamic> json) {
    return MetalRates(
      goldRatePerGram: json['goldRatePerGram']?.toDouble() ?? 0.0,
      silverRatePerGram: json['silverRatePerGram']?.toDouble() ?? 0.0,
      currency: json['currency'] ?? 'INR',
      lastUpdated: DateTime.tryParse(json['lastUpdated'] ?? '') ?? DateTime.now(),
      location: json['location'],
      isOffline: json['isOffline'] ?? false,
      isCached: json['isCached'] ?? false,
    );
  }

  // Offline default rates, calibrated to the Indian retail benchmark
  // (Goodreturns, 9 December 2026): 24K gold ₹13,102/g, silver ₹170/g.
  factory MetalRates.defaultRates() {
    return MetalRates(
      goldRatePerGram: 13102.0,
      silverRatePerGram: 170.0,
      currency: 'INR',
      isOffline: true,
      lastUpdated: DateTime.now().subtract(const Duration(days: 1)),
    );
  }
}
