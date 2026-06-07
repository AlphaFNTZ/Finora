import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_constants.dart';

class ReportsLocalDatasource {
  const ReportsLocalDatasource(this._db);

  final AppDatabase _db;

  // --- gastos por categoria ---
  Future<List<Map<String, dynamic>>> getCategoryTotals({
    required String from,
    required String to,
  }) async {
    final db = await _db.database;

    return db.rawQuery(
      '''
      SELECT
        t.${TransactionColumns.categoryId}  AS category_id,
        c.${CategoryColumns.name}           AS category_name,
        c.${CategoryColumns.color}          AS color,
        SUM(t.${TransactionColumns.amount}) AS total
      FROM ${DbTables.transactions} t
      INNER JOIN ${DbTables.categories} c
        ON t.${TransactionColumns.categoryId} = c.${CategoryColumns.id}
      WHERE
        t.${TransactionColumns.type} = 'expense'
        AND t.${TransactionColumns.date} >= ?
        AND t.${TransactionColumns.date} <= ?
      GROUP BY t.${TransactionColumns.categoryId}
      ORDER BY total DESC
    ''',
      [from, to],
    );
  }

  // --- receita por mes ---
  Future<List<Map<String, dynamic>>> getMonthlyTotals({
    required String from,
    required String to,
  }) async {
    final db = await _db.database;

    return db.rawQuery(
      '''
      SELECT
        strftime('%Y-%m', ${TransactionColumns.date})              AS month,
        SUM(CASE WHEN ${TransactionColumns.type} = 'income'
                 THEN ${TransactionColumns.amount} ELSE 0 END)    AS total_income,
        SUM(CASE WHEN ${TransactionColumns.type} = 'expense'
                 THEN ${TransactionColumns.amount} ELSE 0 END)    AS total_expense
      FROM ${DbTables.transactions}
      WHERE
        ${TransactionColumns.date} >= ?
        AND ${TransactionColumns.date} <= ?
      GROUP BY strftime('%Y-%m', ${TransactionColumns.date})
      ORDER BY month ASC
    ''',
      [from, to],
    );
  }

  // --- receita x despesa por mes ---
  Future<Map<String, dynamic>> getIncomeExpenseTotals({
    required String from,
    required String to,
  }) async {
    final db = await _db.database;

    final rows = await db.rawQuery(
      '''
      SELECT
        SUM(CASE WHEN ${TransactionColumns.type} = 'income'
                 THEN ${TransactionColumns.amount} ELSE 0 END) AS total_income,
        SUM(CASE WHEN ${TransactionColumns.type} = 'expense'
                 THEN ${TransactionColumns.amount} ELSE 0 END) AS total_expense
      FROM ${DbTables.transactions}
      WHERE
        ${TransactionColumns.date} >= ?
        AND ${TransactionColumns.date} <= ?
    ''',
      [from, to],
    );

    return rows.first;
  }
}
