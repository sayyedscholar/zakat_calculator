/// Tracks the lunar year (Hawl) over a person's zakatable wealth.
///
/// Zakat becomes due when wealth has stayed at or above the nisab for one
/// complete lunar year (~354 days).
class HawlRecord {
  final DateTime startDate;
  final double wealthAtStart;
  final String note;

  HawlRecord({
    required this.startDate,
    this.wealthAtStart = 0,
    this.note = '',
  });

  static const int lunarYearDays = 354;

  DateTime get dueDate => startDate.add(const Duration(days: lunarYearDays));

  int get daysRemaining {
    final diff = dueDate.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get isDue => !DateTime.now().isBefore(dueDate);

  double get progress {
    final total = dueDate.difference(startDate).inHours;
    if (total <= 0) return 1;
    final elapsed = DateTime.now().difference(startDate).inHours;
    final value = elapsed / total;
    if (value < 0) return 0;
    if (value > 1) return 1;
    return value;
  }

  Map<String, dynamic> toJson() => {
        'startDate': startDate.toIso8601String(),
        'wealthAtStart': wealthAtStart,
        'note': note,
      };

  factory HawlRecord.fromJson(Map<String, dynamic> json) => HawlRecord(
        startDate:
            DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
        wealthAtStart: json['wealthAtStart']?.toDouble() ?? 0,
        note: json['note'] ?? '',
      );
}
