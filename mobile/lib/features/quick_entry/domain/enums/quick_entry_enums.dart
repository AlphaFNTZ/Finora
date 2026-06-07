enum QuickTransactionType { receita, despesa }

enum PaymentMethod { dinheiro, pix, credito, debito }

enum EntryMethod { dinheiro, pix, ted, folha }

enum Category { alimentacao, transporte, moradia, lazer, saude, educacao }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.dinheiro => 'Dinheiro',
    PaymentMethod.pix => 'PIX',
    PaymentMethod.credito => 'Crédito',
    PaymentMethod.debito => 'Debito',
  };
}

extension EntryMethodX on EntryMethod {
  String get label => switch (this) {
    EntryMethod.dinheiro => 'Dinheiro',
    EntryMethod.pix => 'PIX',
    EntryMethod.ted => 'TED',
    EntryMethod.folha => 'Folha de pag.',
  };
}

extension CategoryX on Category {
  String get label => switch (this) {
    Category.alimentacao => 'Alimentação',
    Category.transporte => 'Transporte',
    Category.moradia => 'Moradia',
    Category.lazer => 'Lazer',
    Category.saude => 'Saúde',
    Category.educacao => 'Educação',
  };
}
