import 'package:flutter_test/flutter_test.dart';
import 'package:sirat_e_mustaqeem/src/features/zakat/data/zakat_calculator.dart';

void main() {
  test('uses selected gold purity for assets and selected gold nisab', () {
    final result = ZakatCalculator.calculate(
      _inputs(
        nisabBasis: ZakatNisabBasis.gold85g21k,
        goldGrams: 100,
        goldKarat: 21,
        gold24PricePerGram: 100,
      ),
    );

    expect(result.goldValue, 8750);
    expect(result.nisabAmount, 7437.5);
    expect(result.isDue, isTrue);
    expect(result.zakatDue, 218.75);
  });

  test('uses silver price for a selected silver nisab', () {
    final result = ZakatCalculator.calculate(
      _inputs(
        nisabBasis: ZakatNisabBasis.silver600g,
        cash: 1000,
        silverPricePerGram: 2,
        hawlCompleted: true,
      ),
    );

    expect(result.nisabAmount, 1200);
    expect(result.isDue, isFalse);
    expect(result.zakatDue, 0);
  });

  test('requires a completed lunar year and caps liability deduction', () {
    final beforeHawl = ZakatCalculator.calculate(
      _inputs(cash: 10000, hawlCompleted: false),
    );
    final overDeducted = ZakatCalculator.calculate(
      _inputs(cash: 10000, deductibleLiabilities: 20000),
    );

    expect(beforeHawl.isDue, isFalse);
    expect(beforeHawl.zakatDue, 0);
    expect(overDeducted.deductibleLiabilities, 10000);
    expect(overDeducted.netZakatableAssets, 0);
  });

  test(
    'rejects negative, non-finite, unsupported currency and missing prices',
    () {
      expect(
        () => ZakatCalculator.calculate(_inputs(cash: -1)),
        throwsArgumentError,
      );
      expect(
        () => ZakatCalculator.calculate(_inputs(cash: double.infinity)),
        throwsArgumentError,
      );
      expect(
        () => ZakatCalculator.calculate(_inputs(currencyCode: 'YER1')),
        throwsArgumentError,
      );
      expect(
        () => ZakatCalculator.calculate(_inputs(gold24PricePerGram: 0)),
        throwsArgumentError,
      );
    },
  );
}

ZakatInputs _inputs({
  String currencyCode = 'YER',
  ZakatNisabBasis nisabBasis = ZakatNisabBasis.gold85g21k,
  double gold24PricePerGram = 100,
  double silverPricePerGram = 2,
  double cash = 0,
  double savings = 0,
  double goldGrams = 0,
  int goldKarat = 24,
  double silverGrams = 0,
  double businessInventory = 0,
  double collectibleReceivables = 0,
  double investmentZakatablePortion = 0,
  double deductibleLiabilities = 0,
  bool hawlCompleted = true,
}) => ZakatInputs(
  currencyCode: currencyCode,
  nisabBasis: nisabBasis,
  gold24PricePerGram: gold24PricePerGram,
  silverPricePerGram: silverPricePerGram,
  cash: cash,
  savings: savings,
  goldGrams: goldGrams,
  goldKarat: goldKarat,
  silverGrams: silverGrams,
  businessInventory: businessInventory,
  collectibleReceivables: collectibleReceivables,
  investmentZakatablePortion: investmentZakatablePortion,
  deductibleLiabilities: deductibleLiabilities,
  hawlCompleted: hawlCompleted,
);
