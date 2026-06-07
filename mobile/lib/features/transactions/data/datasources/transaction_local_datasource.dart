import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_constants.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class TransactionLocalDatasource {
  TransactionLocalDatasource({AppDatabase? db})
    : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  // --- retorna todas as transações ---
  Future<List<TransactionModel>> getAll() async {
    final database = await _db.database;

    final rows = await database.rawQuery('''
      SELECT
        t.${TransactionColumns.id}            AS t_id,
        t.${TransactionColumns.title}         AS t_title,
        t.${TransactionColumns.amount}        AS t_amount,
        t.${TransactionColumns.type}          AS t_type,
        t.${TransactionColumns.date}          AS t_date,
        t.${TransactionColumns.notes}         AS t_notes,
        t.${TransactionColumns.paymentMethod} AS t_payment_method,
        c.${CategoryColumns.id}               AS cat_id,
        c.${CategoryColumns.name}             AS cat_name,
        c.${CategoryColumns.icon}             AS cat_icon,
        c.${CategoryColumns.color}            AS cat_color,
        c.${CategoryColumns.type}             AS cat_type
      FROM ${DbTables.transactions} t
      LEFT JOIN ${DbTables.categories} c
        ON t.${TransactionColumns.categoryId} = c.${CategoryColumns.id}
      ORDER BY t.${TransactionColumns.date} DESC
    ''');

    return rows.map(_rowToModel).toList();
  }

  // --- retorna uma transação pelo id ---
  Future<TransactionModel?> getById(String id) async {
    final database = await _db.database;

    final rows = await database.rawQuery(
      '''
      SELECT
        t.${TransactionColumns.id}            AS t_id,
        t.${TransactionColumns.title}         AS t_title,
        t.${TransactionColumns.amount}        AS t_amount,
        t.${TransactionColumns.type}          AS t_type,
        t.${TransactionColumns.date}          AS t_date,
        t.${TransactionColumns.notes}         AS t_notes,
        t.${TransactionColumns.paymentMethod} AS t_payment_method,
        c.${CategoryColumns.id}               AS cat_id,
        c.${CategoryColumns.name}             AS cat_name,
        c.${CategoryColumns.icon}             AS cat_icon,
        c.${CategoryColumns.color}            AS cat_color,
        c.${CategoryColumns.type}             AS cat_type
      FROM ${DbTables.transactions} t
      LEFT JOIN ${DbTables.categories} c
        ON t.${TransactionColumns.categoryId} = c.${CategoryColumns.id}
      WHERE t.${TransactionColumns.id} = ?
      LIMIT 1
    ''',
      [id],
    );

    if (rows.isEmpty) return null;
    return _rowToModel(rows.first);
  }

  // --- salva uma transação ---
  Future<void> save(TransactionModel model) async {
    final database = await _db.database;
    await database.insert(
      DbTables.transactions,
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- exclui uma transação ---
  Future<void> delete(String id) async {
    final database = await _db.database;
    await database.delete(
      DbTables.transactions,
      where: '${TransactionColumns.id} = ?',
      whereArgs: [id],
    );
  }

  // --- Calculos ---

  // --- soma de todas as receitas do mes ou ano fornecidos ---
  Future<double> sumIncomeForMonth(int year, int month) =>
      _sumByTypeAndMonth('income', year, month);

  // --- soma de todas as despesas do mes ou ano fornecidos ---
  Future<double> sumExpenseForMonth(int year, int month) =>
      _sumByTypeAndMonth('expense', year, month);

  // --- soma de todas as despesas a partir de uma data ---
  Future<double> sumExpenseSince(DateTime since) async {
    final database = await _db.database;
    final result = await database.rawQuery(
      '''
      SELECT COALESCE(SUM(${TransactionColumns.amount}), 0) AS total
      FROM ${DbTables.transactions}
      WHERE ${TransactionColumns.type} = 'expense'
        AND ${TransactionColumns.date} >= ?
    ''',
      [since.toIso8601String()],
    );
    return (result.first['total'] as num).toDouble();
  }

  // --- saldo acumulado de todas as transações (receitas − despesas) ---
  Future<double> getBalance() async {
    final database = await _db.database;
    final result = await database.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'income'  THEN ${TransactionColumns.amount} ELSE 0 END), 0)
      - COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'expense' THEN ${TransactionColumns.amount} ELSE 0 END), 0)
      AS balance
      FROM ${DbTables.transactions}
    ''');
    return (result.first['balance'] as num).toDouble();
  }

  // --- saldo acumulado até o último dia do mês anterior ---
  Future<double> getBalanceUpToEndOfLastMonth(int year, int month) async {
    final database = await _db.database;
    final firstOfMonth = DateTime(year, month, 1).toIso8601String();

    final result = await database.rawQuery(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'income'  THEN ${TransactionColumns.amount} ELSE 0 END), 0)
      - COALESCE(SUM(CASE WHEN ${TransactionColumns.type} = 'expense' THEN ${TransactionColumns.amount} ELSE 0 END), 0)
      AS balance
      FROM ${DbTables.transactions}
      WHERE ${TransactionColumns.date} < ?
    ''',
      [firstOfMonth],
    );

    return (result.first['balance'] as num).toDouble();
  }

  // --- retorna as 10 transações mais recentes ---
  Future<List<TransactionModel>> getRecent({int limit = 10}) async {
    final database = await _db.database;

    final rows = await database.rawQuery(
      '''
      SELECT
        t.${TransactionColumns.id}            AS t_id,
        t.${TransactionColumns.title}         AS t_title,
        t.${TransactionColumns.amount}        AS t_amount,
        t.${TransactionColumns.type}          AS t_type,
        t.${TransactionColumns.date}          AS t_date,
        t.${TransactionColumns.notes}         AS t_notes,
        t.${TransactionColumns.paymentMethod} AS t_payment_method,
        c.${CategoryColumns.id}               AS cat_id,
        c.${CategoryColumns.name}             AS cat_name,
        c.${CategoryColumns.icon}             AS cat_icon,
        c.${CategoryColumns.color}            AS cat_color,
        c.${CategoryColumns.type}             AS cat_type
      FROM ${DbTables.transactions} t
      LEFT JOIN ${DbTables.categories} c
        ON t.${TransactionColumns.categoryId} = c.${CategoryColumns.id}
      ORDER BY t.${TransactionColumns.date} DESC
      LIMIT ?
    ''',
      [limit],
    );

    return rows.map(_rowToModel).toList();
  }

  // --- Categorias ---

  // --- retorna todas as categorias ---
  Future<List<CategoryModel>> getAllCategories() async {
    final database = await _db.database;
    final rows = await database.query(DbTables.categories);
    return rows.map(CategoryModel.fromMap).toList();
  }

  // --- retorna uma categoria pelo id ---
  Future<CategoryModel?> getCategoryById(String id) async {
    final database = await _db.database;
    final rows = await database.query(
      DbTables.categories,
      where: '${CategoryColumns.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CategoryModel.fromMap(rows.first);
  }

  // --- Helpers ---

  TransactionModel _rowToModel(Map<String, dynamic> row) {
    final categoryMap = <String, dynamic>{
      CategoryColumns.id: row['cat_id'],
      CategoryColumns.name: row['cat_name'],
      CategoryColumns.icon: row['cat_icon'],
      CategoryColumns.color: row['cat_color'],
      CategoryColumns.type: row['cat_type'],
    };

    final txMap = <String, dynamic>{
      TransactionColumns.id: row['t_id'],
      TransactionColumns.title: row['t_title'],
      TransactionColumns.amount: row['t_amount'],
      TransactionColumns.type: row['t_type'],
      TransactionColumns.date: row['t_date'],
      TransactionColumns.notes: row['t_notes'],
      TransactionColumns.paymentMethod: row['t_payment_method'],
    };

    return TransactionModel.fromMap(txMap, categoryMap: categoryMap);
  }

  Future<double> _sumByTypeAndMonth(String type, int year, int month) async {
    final database = await _db.database;

    final from = DateTime(year, month, 1).toIso8601String();
    final to = DateTime(year, month + 1, 1).toIso8601String();

    final result = await database.rawQuery(
      '''
      SELECT COALESCE(SUM(${TransactionColumns.amount}), 0) AS total
      FROM ${DbTables.transactions}
      WHERE ${TransactionColumns.type} = ?
        AND ${TransactionColumns.date} >= ?
        AND ${TransactionColumns.date} <  ?
    ''',
      [type, from, to],
    );

    return (result.first['total'] as num).toDouble();
  }
}
