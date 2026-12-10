/// Gregorian ⇄ Hijri conversion using the arithmetic (tabular) Islamic
/// calendar. It can differ from local moon sighting by a day, which is
/// acceptable for an at-a-glance calendar and is labelled as an estimate.
///
/// Verified against known dates:
///   2026-02-18 → 1 Ramadan 1447
///   2026-03-20 → 1 Shawwal 1447 (Eid al-Fitr)
///   2026-05-27 → 10 Dhu al-Hijjah 1447 (Eid al-Adha)
///   2026-06-17 → 1 Muharram 1448
///   2027-02-08 → 1 Ramadan 1448
class HijriDate {
  final int year;
  final int month;
  final int day;

  const HijriDate(this.year, this.month, this.day);

  static const List<String> _monthsEn = [
    'Muharram',
    'Safar',
    "Rabi' al-Awwal",
    "Rabi' al-Thani",
    'Jumada al-Awwal',
    'Jumada al-Thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhu al-Qi'dah",
    'Dhu al-Hijjah',
  ];

  static const List<String> _monthsUr = [
    'محرم',
    'صفر',
    'ربیع الاول',
    'ربیع الثانی',
    'جمادی الاول',
    'جمادی الثانی',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذیقعدہ',
    'ذی الحجہ',
  ];

  static const List<String> _monthsAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> _monthsHi = [
    'मुहर्रम',
    'सफ़र',
    'रबीउल अव्वल',
    'रबीउस सानी',
    'जमादिउल अव्वल',
    'जमादिउस सानी',
    'रजब',
    'शाबान',
    'रमज़ान',
    'शव्वाल',
    'ज़िलक़ादा',
    'ज़िलहिज्जा',
  ];

  static List<String> monthsFor(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return _monthsUr;
      case 'ar':
        return _monthsAr;
      case 'hi':
        return _monthsHi;
      default:
        return _monthsEn;
    }
  }

  String monthName(String languageCode) {
    final months = monthsFor(languageCode);
    return months[(month - 1).clamp(0, 11)];
  }

  String format(String languageCode) =>
      '$day ${monthName(languageCode)} $year';

  /// Days in a Hijri month.
  static int daysInMonth(int year, int month) {
    final start = _hijriToJulian(year, month, 1);
    final next = month == 12
        ? _hijriToJulian(year + 1, 1, 1)
        : _hijriToJulian(year, month + 1, 1);
    return next - start;
  }

  /// Converts a Gregorian date to the Hijri calendar.
  static HijriDate fromGregorian(DateTime date) {
    final jd = _gregorianToJulianDay(date.year, date.month, date.day);
    final days = jd - 1948440;
    final year = (30 * days + 10646) ~/ 10631;
    final month = _min(
      12,
      ((days - 29 - (3 + 11 * year) ~/ 30 - (year - 1) * 354) / 29.5)
              .ceil() +
          1,
    );
    final day = days -
        (29.5 * (month - 1)).ceil() -
        (year - 1) * 354 -
        (3 + 11 * year) ~/ 30 +
        1;
    return HijriDate(year, month, day);
  }

  /// Converts a Hijri date back to Gregorian.
  static DateTime toGregorian(int year, int month, int day) {
    return _julianDayToGregorian(_hijriToJulian(year, month, day));
  }

  static int _min(int a, int b) => a < b ? a : b;

  static int _hijriToJulian(int year, int month, int day) {
    return day +
        (29.5 * (month - 1)).ceil() +
        (year - 1) * 354 +
        (3 + 11 * year) ~/ 30 +
        1948439;
  }

  static int _gregorianToJulianDay(int year, int month, int day) {
    final a = (14 - month) ~/ 12;
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;
    return day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  static DateTime _julianDayToGregorian(int jd) {
    final a = jd + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - (146097 * b) ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    final day = e - (153 * m + 2) ~/ 5 + 1;
    final month = m + 3 - 12 * (m ~/ 10);
    final year = 100 * b + d - 4800 + m ~/ 10;
    return DateTime(year, month, day);
  }
}
