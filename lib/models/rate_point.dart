/// A single saved metal-rate observation, used for the in-app trend chart.
class RatePoint {
  final DateTime date;
  final double gold;
  final double silver;

  RatePoint({required this.date, required this.gold, required this.silver});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'gold': gold,
        'silver': silver,
      };

  factory RatePoint.fromJson(Map<String, dynamic> json) => RatePoint(
        date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
        gold: json['gold']?.toDouble() ?? 0,
        silver: json['silver']?.toDouble() ?? 0,
      );
}
