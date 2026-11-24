enum ZakatNisabBasis {
  gold85g21k('gold_85g_21k'),
  gold85g24k('gold_85g_24k'),
  silver595g('silver_595g'),
  silver600g('silver_600g');

  const ZakatNisabBasis(this.code);

  final String code;

  static ZakatNisabBasis fromCode(String code) => values.firstWhere(
    (basis) => basis.code == code,
    orElse: () => ZakatNisabBasis.gold85g21k,
  );
}

class ZakatInputs {
  const ZakatInputs({
    required this.currencyCode,
    required this.nisabBasis,
    required this.gold24PricePerGram,
    required this.silverPricePerGram,
    required this.cash,
    required this.savings,
    required this.goldGrams,
    required this.goldKarat,
    required this.silverGrams,
    required this.businessInventory,
    required this.collectibleReceivables,
    required this.investmentZakatablePortion,
    required this.deductibleLiabilities,
    required this.hawlCompleted,
  });

  final String currencyCode;
  final ZakatNisabBasis nisabBasis;
  final double gold24PricePerGram;
  final double silverPricePerGram;
  final double cash;
  final double savings;
  final double goldGrams;
  final int goldKarat;
  final double silverGrams;
  final double businessInventory;
  final double collectibleReceivables;
  final double investmentZakatablePortion;
  final double deductibleLiabilities;
  final bool hawlCompleted;

  Map<String, Object?> toJson() => {
    'currencyCode': currencyCode,
    'nisabBasis': nisabBasis.code,
    'gold24PricePerGram': gold24PricePerGram,
    'silverPricePerGram': silverPricePerGram,
    'cash': cash,
    'savings': savings,
    'goldGrams': goldGrams,
    'goldKarat': goldKarat,
    'silverGrams': silverGrams,
    'businessInventory': businessInventory,
    'collectibleReceivables': collectibleReceivables,
    'investmentZakatablePortion': investmentZakatablePortion,
    'deductibleLiabilities': deductibleLiabilities,
    'hawlCompleted': hawlCompleted,
  };

  factory ZakatInputs.fromJson(Map<String, Object?> json) => ZakatInputs(
    currencyCode: json['currencyCode'] as String,
    nisabBasis: ZakatNisabBasis.fromCode(json['nisabBasis'] as String),
    gold24PricePerGram: (json['gold24PricePerGram'] as num).toDouble(),
    silverPricePerGram: (json['silverPricePerGram'] as num).toDouble(),
    cash: (json['cash'] as num).toDouble(),
    savings: (json['savings'] as num).toDouble(),
    goldGrams: (json['goldGrams'] as num).toDouble(),
    goldKarat: (json['goldKarat'] as num).toInt(),
    silverGrams: (json['silverGrams'] as num).toDouble(),
    businessInventory: (json['businessInventory'] as num).toDouble(),
    collectibleReceivables: (json['collectibleReceivables'] as num).toDouble(),
    investmentZakatablePortion: (json['investmentZakatablePortion'] as num)
        .toDouble(),
    deductibleLiabilities: (json['deductibleLiabilities'] as num).toDouble(),
    hawlCompleted: json['hawlCompleted'] as bool,
  );
}

class ZakatResult {
  const ZakatResult({
    required this.cashAndSavings,
    required this.goldValue,
    required this.silverValue,
    required this.businessInventory,
    required this.collectibleReceivables,
    required this.investmentZakatablePortion,
    required this.grossAssets,
    required this.deductibleLiabilities,
    required this.netZakatableAssets,
    required this.nisabAmount,
    required this.hawlCompleted,
    required this.isDue,
    required this.zakatDue,
  });

  final double cashAndSavings;
  final double goldValue;
  final double silverValue;
  final double businessInventory;
  final double collectibleReceivables;
  final double investmentZakatablePortion;
  final double grossAssets;
  final double deductibleLiabilities;
  final double netZakatableAssets;
  final double nisabAmount;
  final bool hawlCompleted;
  final bool isDue;
  final double zakatDue;
}

class ZakatCalculator {
  static const double zakatRate = 0.025;
  static const Set<int> supportedGoldKarat = {14, 18, 21, 22, 24};

  static ZakatResult calculate(ZakatInputs inputs) {
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(inputs.currencyCode)) {
      throw ArgumentError.value(inputs.currencyCode, 'currencyCode');
    }
    if (!supportedGoldKarat.contains(inputs.goldKarat)) {
      throw ArgumentError.value(inputs.goldKarat, 'goldKarat');
    }
    final nisabPrice = switch (inputs.nisabBasis) {
      ZakatNisabBasis.gold85g21k ||
      ZakatNisabBasis.gold85g24k => inputs.gold24PricePerGram,
      ZakatNisabBasis.silver595g ||
      ZakatNisabBasis.silver600g => inputs.silverPricePerGram,
    };
    if (!nisabPrice.isFinite || nisabPrice <= 0) {
      throw ArgumentError('Enter the market price used by the Nisab method.');
    }

    final values = <double>[
      inputs.gold24PricePerGram,
      inputs.silverPricePerGram,
      inputs.cash,
      inputs.savings,
      inputs.goldGrams,
      inputs.silverGrams,
      inputs.businessInventory,
      inputs.collectibleReceivables,
      inputs.investmentZakatablePortion,
      inputs.deductibleLiabilities,
    ];
    if (values.any((value) => !value.isFinite || value < 0)) {
      throw ArgumentError('Zakat values must be finite and non-negative.');
    }

    final cashAndSavings = inputs.cash + inputs.savings;
    final goldValue =
        inputs.goldGrams * inputs.gold24PricePerGram * inputs.goldKarat / 24;
    final silverValue = inputs.silverGrams * inputs.silverPricePerGram;
    final grossAssets =
        cashAndSavings +
        goldValue +
        silverValue +
        inputs.businessInventory +
        inputs.collectibleReceivables +
        inputs.investmentZakatablePortion;
    if (!grossAssets.isFinite) {
      throw ArgumentError('Zakat assets exceed the supported amount.');
    }
    final deductibleLiabilities = inputs.deductibleLiabilities
        .clamp(0, grossAssets)
        .toDouble();
    final netAssets = (grossAssets - deductibleLiabilities)
        .clamp(0, double.maxFinite)
        .toDouble();
    final nisabAmount = switch (inputs.nisabBasis) {
      ZakatNisabBasis.gold85g21k => 85 * inputs.gold24PricePerGram * 21 / 24,
      ZakatNisabBasis.gold85g24k => 85 * inputs.gold24PricePerGram,
      ZakatNisabBasis.silver595g => 595 * inputs.silverPricePerGram,
      ZakatNisabBasis.silver600g => 600 * inputs.silverPricePerGram,
    };
    final isDue =
        inputs.hawlCompleted && nisabAmount > 0 && netAssets >= nisabAmount;
    final zakatDue = isDue ? netAssets * zakatRate : 0.0;
    if (!nisabAmount.isFinite || !zakatDue.isFinite) {
      throw ArgumentError('Zakat calculation exceeds the supported amount.');
    }

    return ZakatResult(
      cashAndSavings: cashAndSavings,
      goldValue: goldValue,
      silverValue: silverValue,
      businessInventory: inputs.businessInventory,
      collectibleReceivables: inputs.collectibleReceivables,
      investmentZakatablePortion: inputs.investmentZakatablePortion,
      grossAssets: grossAssets,
      deductibleLiabilities: deductibleLiabilities,
      netZakatableAssets: netAssets,
      nisabAmount: nisabAmount,
      hawlCompleted: inputs.hawlCompleted,
      isDue: isDue,
      zakatDue: zakatDue,
    );
  }
}
