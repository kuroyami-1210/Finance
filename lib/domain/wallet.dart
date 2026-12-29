enum Wallet { cash, balance }

enum TransactionKind { regular, cashWithdrawal, topUp }

extension WalletLabels on Wallet {
  String get label => switch (this) {
    Wallet.cash => 'Cash',
    Wallet.balance => 'Saldo',
  };
}

extension TransactionKindLabels on TransactionKind {
  String get label => switch (this) {
    TransactionKind.regular => '',
    TransactionKind.cashWithdrawal => 'Tarik Tunai',
    TransactionKind.topUp => 'Top Up',
  };
}
