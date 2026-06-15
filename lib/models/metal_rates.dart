class MetalRates {
  final double goldRatePerGram;
  final double silverRatePerGram;
  final String currency;
  final DateTime lastUpdated;
  final String? location; // City/location this rate applies to
  final bool isOffline; // Whether these are live or fallback rates

  MetalRates({
    required this.goldRatePerGram,
    required this.silverRatePerGram,
    this.currency = 'INR',
    DateTime? lastUpdated,
    this.location,
    this.isOffline = false,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'goldRatePerGram': goldRatePerGram,
      'silverRatePerGram': silverRatePerGram,
      'currency': currency,
      'lastUpdated': lastUpdated.toIso8601String(),
      'location': location,
      'isOffline': isOffline,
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
    );
  }

  // Current offline default rates (Updated for 2024/2025 realistic prices)
  factory MetalRates.defaultRates() {
    return MetalRates(
      goldRatePerGram: 7800.0,  // Realistic INR Gold Rate
      silverRatePerGram: 95.0,  // Realistic INR Silver Rate
      currency: 'INR',
      isOffline: true,
      lastUpdated: DateTime.now().subtract(const Duration(days: 1)),
    );
  }
}