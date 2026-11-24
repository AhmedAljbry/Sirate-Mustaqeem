import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'zakat_calculator.dart';

class ZakatCalculationRecord {
  const ZakatCalculationRecord({
    required this.id,
    required this.createdAt,
    required this.inputs,
    required this.result,
  });

  final int id;
  final DateTime createdAt;
  final ZakatInputs inputs;
  final ZakatResult result;

  factory ZakatCalculationRecord.fromMap(Map<String, Object?> row) {
    final inputJson = jsonDecode(row['inputs_json']! as String) as Map;
    final inputs = ZakatInputs.fromJson(
      inputJson.map((key, value) => MapEntry(key.toString(), value as Object?)),
    );
    final hawlCompleted = row['hawl_completed'] == 1;
    final due = (row['zakat_due']! as num).toDouble();
    return ZakatCalculationRecord(
      id: row['id']! as int,
      createdAt: DateTime.parse(row['created_at']! as String),
      inputs: inputs,
      result: ZakatResult(
        cashAndSavings: inputs.cash + inputs.savings,
        goldValue:
            inputs.goldGrams *
            inputs.gold24PricePerGram *
            inputs.goldKarat /
            24,
        silverValue: inputs.silverGrams * inputs.silverPricePerGram,
        businessInventory: inputs.businessInventory,
        collectibleReceivables: inputs.collectibleReceivables,
        investmentZakatablePortion: inputs.investmentZakatablePortion,
        grossAssets: (row['asset_total']! as num).toDouble(),
        deductibleLiabilities: (row['deductible_liabilities']! as num)
            .toDouble(),
        netZakatableAssets: (row['zakatable_amount']! as num).toDouble(),
        nisabAmount: (row['nisab_amount']! as num).toDouble(),
        hawlCompleted: hawlCompleted,
        isDue: due > 0,
        zakatDue: due,
      ),
    );
  }

  Map<String, Object?> toDatabaseMap() => {
    'created_at': createdAt.toIso8601String(),
    'currency_code': inputs.currencyCode,
    'nisab_basis': inputs.nisabBasis.code,
    'hawl_completed': inputs.hawlCompleted ? 1 : 0,
    'nisab_amount': result.nisabAmount,
    'asset_total': result.grossAssets,
    'deductible_liabilities': result.deductibleLiabilities,
    'zakatable_amount': result.netZakatableAssets,
    'zakat_due': result.zakatDue,
    'inputs_json': jsonEncode(inputs.toJson()),
  };
}

class ZakatRepository {
  const ZakatRepository(this._database);

  final Database _database;

  static Future<void> ensureSchema(DatabaseExecutor executor) async {
    await executor.execute('''
      CREATE TABLE IF NOT EXISTS zakat_calculations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        created_at TEXT NOT NULL,
        currency_code TEXT NOT NULL CHECK (length(currency_code) = 3),
        nisab_basis TEXT NOT NULL CHECK (
          nisab_basis IN (
            'gold_85g_21k', 'gold_85g_24k', 'silver_595g', 'silver_600g'
          )
        ),
        hawl_completed INTEGER NOT NULL CHECK (hawl_completed IN (0, 1)),
        nisab_amount REAL NOT NULL CHECK (nisab_amount >= 0),
        asset_total REAL NOT NULL CHECK (asset_total >= 0),
        deductible_liabilities REAL NOT NULL CHECK (
          deductible_liabilities >= 0
        ),
        zakatable_amount REAL NOT NULL CHECK (zakatable_amount >= 0),
        zakat_due REAL NOT NULL CHECK (zakat_due >= 0),
        inputs_json TEXT NOT NULL
      )
    ''');
    await executor.execute('''
      CREATE INDEX IF NOT EXISTS idx_zakat_calculations_created
      ON zakat_calculations(created_at DESC)
    ''');
  }

  Future<void> save(ZakatInputs inputs, ZakatResult result) async {
    final record = ZakatCalculationRecord(
      id: 0,
      createdAt: DateTime.now(),
      inputs: inputs,
      result: result,
    );
    await _database.insert('zakat_calculations', record.toDatabaseMap());
  }

  Future<List<ZakatCalculationRecord>> recent({int limit = 25}) async {
    final rows = await _database.query(
      'zakat_calculations',
      orderBy: 'created_at DESC, id DESC',
      limit: limit.clamp(1, 100).toInt(),
    );
    return rows.map(ZakatCalculationRecord.fromMap).toList(growable: false);
  }

  Future<void> delete(int id) async {
    await _database.delete(
      'zakat_calculations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
