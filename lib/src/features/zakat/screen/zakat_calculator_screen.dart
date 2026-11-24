import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../data/zakat_calculator.dart';
import '../data/zakat_repository.dart';

class ZakatCalculatorScreen extends StatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  State<ZakatCalculatorScreen> createState() => _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState extends State<ZakatCalculatorScreen> {
  final _currencyController = TextEditingController(text: 'YER');
  final _goldPriceController = TextEditingController();
  final _silverPriceController = TextEditingController();
  final _cashController = TextEditingController();
  final _savingsController = TextEditingController();
  final _goldWeightController = TextEditingController();
  final _silverWeightController = TextEditingController();
  final _inventoryController = TextEditingController();
  final _receivablesController = TextEditingController();
  final _investmentsController = TextEditingController();
  final _liabilitiesController = TextEditingController();

  Database? _database;
  Future<List<ZakatCalculationRecord>>? _historyFuture;
  ZakatNisabBasis _nisabBasis = ZakatNisabBasis.gold85g21k;
  int _goldKarat = 24;
  bool _hawlCompleted = false;
  ZakatInputs? _calculatedInputs;
  ZakatResult? _result;
  bool _saving = false;

  @override
  void dispose() {
    _currencyController.dispose();
    _goldPriceController.dispose();
    _silverPriceController.dispose();
    _cashController.dispose();
    _savingsController.dispose();
    _goldWeightController.dispose();
    _silverWeightController.dispose();
    _inventoryController.dispose();
    _receivablesController.dispose();
    _investmentsController.dispose();
    _liabilitiesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    if (!identical(database, _database)) {
      _database = database;
      _historyFuture = database == null
          ? null
          : ZakatRepository(database).recent();
    }

    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Zakat Calculator')),
      body: database == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: LocalizedText(
                            'Zakat calculation is an estimate. Nisab, jewelry, investments, and deductible debts can differ by scholarly method. Enter the prices and method you follow.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LocalizedText(
                          'Market prices and method',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 8.h),
                        _textField(
                          label: 'Currency code',
                          controller: _currencyController,
                          keyboardType: TextInputType.text,
                          capitalization: TextCapitalization.characters,
                        ),
                        _textField(
                          label: 'Gold price per gram (24k)',
                          controller: _goldPriceController,
                        ),
                        _textField(
                          label: 'Silver price per gram',
                          controller: _silverPriceController,
                        ),
                        SizedBox(height: 6.h),
                        DropdownButtonFormField<ZakatNisabBasis>(
                          initialValue: _nisabBasis,
                          decoration: InputDecoration(
                            label: const LocalizedText('Nisab method'),
                            border: const OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                          ),
                          items: ZakatNisabBasis.values
                              .map(
                                (basis) => DropdownMenuItem(
                                  value: basis,
                                  child: LocalizedText(_basisLabel(basis)),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _nisabBasis = value;
                                _result = null;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LocalizedText(
                          'Assets and liabilities',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 8.h),
                        _textField(label: 'Cash', controller: _cashController),
                        _textField(
                          label: 'Savings',
                          controller: _savingsController,
                        ),
                        _textField(
                          label: 'Gold weight (grams)',
                          controller: _goldWeightController,
                        ),
                        DropdownButtonFormField<int>(
                          initialValue: _goldKarat,
                          decoration: InputDecoration(
                            label: const LocalizedText('Gold purity'),
                            border: const OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                          ),
                          items:
                              (ZakatCalculator.supportedGoldKarat.toList()
                                    ..sort())
                                  .map(
                                    (karat) => DropdownMenuItem(
                                      value: karat,
                                      child: Text('$karat k'),
                                    ),
                                  )
                                  .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _goldKarat = value;
                                _result = null;
                              });
                            }
                          },
                        ),
                        _textField(
                          label: 'Silver weight (grams)',
                          controller: _silverWeightController,
                        ),
                        _textField(
                          label: 'Trade inventory',
                          controller: _inventoryController,
                        ),
                        _textField(
                          label: 'Collectible receivables',
                          controller: _receivablesController,
                        ),
                        _textField(
                          label: 'Zakatable investment portion',
                          controller: _investmentsController,
                        ),
                        _textField(
                          label: 'Deductible current liabilities',
                          controller: _liabilitiesController,
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: _hawlCompleted,
                          title: const LocalizedText(
                            'A lunar year (hawl) has passed',
                          ),
                          onChanged: (value) => setState(() {
                            _hawlCompleted = value;
                            _result = null;
                          }),
                        ),
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _calculate,
                            icon: const Icon(Icons.calculate_outlined),
                            label: const LocalizedText('Calculate zakat'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_result != null) ...[
                  SizedBox(height: 12.h),
                  _buildResultCard(context, database),
                ],
                SizedBox(height: 16.h),
                LocalizedText(
                  'Calculation history',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 8.h),
                _buildHistory(context, database),
              ],
            ),
    );
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = const TextInputType.numberWithOptions(
      decimal: true,
    ),
    TextCapitalization capitalization = TextCapitalization.none,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 10.h),
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: TextInputAction.next,
      onChanged: (_) {
        if (_result != null) setState(() => _result = null);
      },
      decoration: InputDecoration(
        label: LocalizedText(label),
        border: const OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      ),
    ),
  );

  Widget _buildResultCard(BuildContext context, Database database) {
    final result = _result!;
    final currency = _calculatedInputs!.currencyCode;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocalizedText(
              result.isDue
                  ? 'Zakat is due under these inputs.'
                  : 'Zakat is not due under these inputs.',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            _resultLine('Gross eligible assets', result.grossAssets, currency),
            _resultLine('Nisab threshold', result.nisabAmount, currency),
            _resultLine(
              'Net zakatable assets',
              result.netZakatableAssets,
              currency,
            ),
            const Divider(),
            _resultLine(
              'Zakat due',
              result.zakatDue,
              currency,
              emphasize: true,
            ),
            SizedBox(height: 10.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _saving ? null : () => _save(database),
                icon: _saving
                    ? SizedBox.square(
                        dimension: 18.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: const LocalizedText('Save calculation'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultLine(
    String label,
    double amount,
    String currency, {
    bool emphasize = false,
  }) => Padding(
    padding: EdgeInsets.symmetric(vertical: 3.h),
    child: Row(
      children: [
        Expanded(child: LocalizedText(label)),
        SizedBox(width: 8.w),
        Text(
          '${amount.toStringAsFixed(2)} $currency',
          style: emphasize
              ? Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ),
  );

  Widget _buildHistory(BuildContext context, Database database) {
    final history = _historyFuture;
    if (history == null) return const SizedBox.shrink();
    return FutureBuilder<List<ZakatCalculationRecord>>(
      future: history,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: LocalizedText('Could not load calculation history.'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: LocalizedText('No saved calculations yet.'),
            ),
          );
        }
        return Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: snapshot.data!
                .map((record) => _historyTile(context, database, record))
                .toList(growable: false),
          ),
        );
      },
    );
  }

  Widget _historyTile(
    BuildContext context,
    Database database,
    ZakatCalculationRecord record,
  ) => ListTile(
    leading: const Icon(Icons.history_rounded),
    title: Text(
      '${record.result.zakatDue.toStringAsFixed(2)} ${record.inputs.currencyCode}',
    ),
    subtitle: Text(
      '${MaterialLocalizations.of(context).formatMediumDate(record.createdAt)} • '
      '${context.tr('Nisab method')}: ${context.tr(_basisLabel(record.inputs.nisabBasis))}',
    ),
    trailing: IconButton(
      tooltip: context.tr('Delete record'),
      onPressed: () => _confirmDelete(database, record),
      icon: const Icon(Icons.delete_outline_rounded),
    ),
  );

  void _calculate() {
    try {
      final inputs = _readInputs();
      final result = ZakatCalculator.calculate(inputs);
      setState(() {
        _calculatedInputs = inputs;
        _result = result;
      });
    } on Object {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Enter valid non-negative amounts and a three-letter currency code.',
            ),
          ),
        ),
      );
    }
  }

  ZakatInputs _readInputs() {
    double amount(TextEditingController controller) {
      final value = double.tryParse(
        controller.text.trim().replaceAll(',', '.'),
      );
      if (value == null || !value.isFinite || value < 0) {
        throw const FormatException('Invalid amount.');
      }
      return value;
    }

    return ZakatInputs(
      currencyCode: _currencyController.text.trim().toUpperCase(),
      nisabBasis: _nisabBasis,
      gold24PricePerGram: amount(_goldPriceController),
      silverPricePerGram: amount(_silverPriceController),
      cash: amount(_cashController),
      savings: amount(_savingsController),
      goldGrams: amount(_goldWeightController),
      goldKarat: _goldKarat,
      silverGrams: amount(_silverWeightController),
      businessInventory: amount(_inventoryController),
      collectibleReceivables: amount(_receivablesController),
      investmentZakatablePortion: amount(_investmentsController),
      deductibleLiabilities: amount(_liabilitiesController),
      hawlCompleted: _hawlCompleted,
    );
  }

  Future<void> _save(Database database) async {
    final inputs = _calculatedInputs;
    final result = _result;
    if (inputs == null || result == null) return;
    setState(() => _saving = true);
    try {
      await ZakatRepository(database).save(inputs, result);
      if (!mounted) return;
      setState(() => _historyFuture = ZakatRepository(database).recent());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('Calculation saved.'))));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not save calculation.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete(
    Database database,
    ZakatCalculationRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const LocalizedText('Delete calculation?'),
        content: const LocalizedText('This local record will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const LocalizedText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const LocalizedText('Delete record'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ZakatRepository(database).delete(record.id);
      if (!mounted) return;
      setState(() => _historyFuture = ZakatRepository(database).recent());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Calculation deleted.'))),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not delete calculation.'))),
        );
      }
    }
  }

  static String _basisLabel(ZakatNisabBasis basis) => switch (basis) {
    ZakatNisabBasis.gold85g21k => 'Gold (85 g, 21k)',
    ZakatNisabBasis.gold85g24k => 'Gold (85 g, 24k)',
    ZakatNisabBasis.silver595g => 'Silver (595 g)',
    ZakatNisabBasis.silver600g => 'Silver (600 g)',
  };
}
