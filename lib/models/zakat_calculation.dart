class ZakatCalculation {
  final double cashInHand;
  final double goldWeight;
  final double silverWeight;
  final double businessAssets;
  final double investmentProperties;
  final double sharesSecurities;
  final double receivableLoans;
  final double otherZakatable;

  // Extended asset classes
  final double cryptocurrency;
  final double retirementFunds; // provident fund, gratuity, pension (accessible)
  final double rentalIncome; // net rental savings
  final double agriculturalProduce; // value of produce at harvest (Ushr)
  final double livestockValue;

  final double payableLoans;
  final double outstandingBills;
  final double goldRatePerGram;
  final double silverRatePerGram;
  final double goldPurity; // 1.0 for 24K, 0.916 for 22K, etc.
  final double silverPurity;

  /// 'silver' (default, most beneficial to the poor) or 'gold'.
  final String nisabMethod;

  /// When true, gold and silver entered are treated as personal jewellery and
  /// excluded from zakatable wealth (the Shafi'i/majority view).
  final bool goldExempt;

  /// Ushr rate applied to agricultural produce: 0, 0.05 (irrigated) or
  /// 0.10 (rain-fed).
  final double ushrRate;

  final String location;
  final DateTime calculationDate;

  ZakatCalculation({
    this.cashInHand = 0,
    this.goldWeight = 0,
    this.silverWeight = 0,
    this.goldPurity = 1.0,
    this.silverPurity = 1.0,
    this.businessAssets = 0,
    this.investmentProperties = 0,
    this.sharesSecurities = 0,
    this.receivableLoans = 0,
    this.otherZakatable = 0,
    this.cryptocurrency = 0,
    this.retirementFunds = 0,
    this.rentalIncome = 0,
    this.agriculturalProduce = 0,
    this.livestockValue = 0,
    this.payableLoans = 0,
    this.outstandingBills = 0,
    required this.goldRatePerGram,
    required this.silverRatePerGram,
    this.nisabMethod = 'silver',
    this.goldExempt = false,
    this.ushrRate = 0.05,
    required this.location,
    DateTime? calculationDate,
  }) : calculationDate = calculationDate ?? DateTime.now();

  static const double nisabSilverGrams = 612.36; // 52.5 tola
  static const double nisabGoldGrams = 87.48; // 7.5 tola
  static const double zakatRate = 0.025;
  static const double gramsPerTola = 11.6638;

  /// Value of the gold and silver actually entered, respecting purity and the
  /// personal-jewellery exemption.
  double get goldValue =>
      goldExempt ? 0 : goldWeight * goldPurity * goldRatePerGram;
  double get silverValue =>
      goldExempt ? 0 : silverWeight * silverPurity * silverRatePerGram;

  double get totalAssets {
    return cashInHand +
        goldValue +
        silverValue +
        businessAssets +
        investmentProperties +
        sharesSecurities +
        receivableLoans +
        otherZakatable +
        cryptocurrency +
        retirementFunds +
        rentalIncome +
        livestockValue;
  }

  double get totalLiabilities {
    return payableLoans + outstandingBills;
  }

  double get netZakatableWealth {
    final net = totalAssets - totalLiabilities;
    return net > 0 ? net : 0;
  }

  double get nisabThreshold {
    if (nisabMethod == 'gold') {
      return nisabGoldGrams * goldRatePerGram;
    }
    return nisabSilverGrams * silverRatePerGram;
  }

  double get nisabThresholdGold {
    return nisabGoldGrams * goldRatePerGram;
  }

  double get nisabThresholdSilver {
    return nisabSilverGrams * silverRatePerGram;
  }

  bool get isEligible {
    return netZakatableWealth >= nisabThreshold;
  }

  double get zakatDue {
    if (!isEligible) return 0;
    return netZakatableWealth * zakatRate;
  }

  /// Ushr on agricultural produce is due at harvest regardless of the lunar
  /// year, so it is calculated separately from the 2.5% zakat.
  double get ushrDue {
    final due = agriculturalProduce * ushrRate;
    return due > 0 ? due : 0;
  }

  double get totalDue => zakatDue + ushrDue;

  Map<String, dynamic> toJson() {
    return {
      'cashInHand': cashInHand,
      'goldWeight': goldWeight,
      'silverWeight': silverWeight,
      'goldPurity': goldPurity,
      'silverPurity': silverPurity,
      'businessAssets': businessAssets,
      'investmentProperties': investmentProperties,
      'sharesSecurities': sharesSecurities,
      'receivableLoans': receivableLoans,
      'otherZakatable': otherZakatable,
      'cryptocurrency': cryptocurrency,
      'retirementFunds': retirementFunds,
      'rentalIncome': rentalIncome,
      'agriculturalProduce': agriculturalProduce,
      'livestockValue': livestockValue,
      'payableLoans': payableLoans,
      'outstandingBills': outstandingBills,
      'goldRatePerGram': goldRatePerGram,
      'silverRatePerGram': silverRatePerGram,
      'nisabMethod': nisabMethod,
      'goldExempt': goldExempt,
      'ushrRate': ushrRate,
      'location': location,
      'calculationDate': calculationDate.toIso8601String(),
    };
  }

  factory ZakatCalculation.fromJson(Map<String, dynamic> json) {
    return ZakatCalculation(
      cashInHand: json['cashInHand']?.toDouble() ?? 0,
      goldWeight: json['goldWeight']?.toDouble() ?? 0,
      silverWeight: json['silverWeight']?.toDouble() ?? 0,
      goldPurity: json['goldPurity']?.toDouble() ?? 1.0,
      silverPurity: json['silverPurity']?.toDouble() ?? 1.0,
      businessAssets: json['businessAssets']?.toDouble() ?? 0,
      investmentProperties: json['investmentProperties']?.toDouble() ?? 0,
      sharesSecurities: json['sharesSecurities']?.toDouble() ?? 0,
      receivableLoans: json['receivableLoans']?.toDouble() ?? 0,
      otherZakatable: json['otherZakatable']?.toDouble() ?? 0,
      cryptocurrency: json['cryptocurrency']?.toDouble() ?? 0,
      retirementFunds: json['retirementFunds']?.toDouble() ?? 0,
      rentalIncome: json['rentalIncome']?.toDouble() ?? 0,
      agriculturalProduce: json['agriculturalProduce']?.toDouble() ?? 0,
      livestockValue: json['livestockValue']?.toDouble() ?? 0,
      payableLoans: json['payableLoans']?.toDouble() ?? 0,
      outstandingBills: json['outstandingBills']?.toDouble() ?? 0,
      goldRatePerGram: json['goldRatePerGram']?.toDouble() ?? 0,
      silverRatePerGram: json['silverRatePerGram']?.toDouble() ?? 0,
      nisabMethod: json['nisabMethod'] ?? 'silver',
      goldExempt: json['goldExempt'] ?? false,
      ushrRate: json['ushrRate']?.toDouble() ?? 0.05,
      location: json['location'] ?? '',
      calculationDate:
          DateTime.tryParse(json['calculationDate'] ?? '') ?? DateTime.now(),
    );
  }
}
