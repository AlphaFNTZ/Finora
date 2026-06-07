abstract final class DbTables {
  static const transactions = 'transactions';
  static const categories = 'categories';
  static const accounts = 'accounts';
  static const settings = 'settings';
}

abstract final class TransactionColumns {
  static const id = 'id';
  static const title = 'title';
  static const amount = 'amount';
  static const type = 'type'; // 'income' | 'expense' | 'transfer'
  static const categoryId = 'category_id';
  // static const accountId     = 'account_id';
  static const date = 'date'; // ISO-8601 string
  static const notes = 'notes';
  static const paymentMethod = 'payment_method';
  static const createdAt = 'created_at';
}

abstract final class CategoryColumns {
  static const id = 'id';
  static const name = 'name';
  static const icon = 'icon';
  static const color = 'color'; // hex string
  static const type = 'type'; // 'income' | 'expense' | 'both'
}

// abstract final class AccountColumns {
//   static const id      = 'id';
//   static const name    = 'name';
//   static const icon    = 'icon';
//   static const balance = 'balance'; // saldo inicial (double como TEXT)
// }

abstract final class SettingsColumns {
  static const key = 'key';
  static const value = 'value';
}
