enum TransactionType {
  income,
  expense;

  String toJson() => name;

  static TransactionType fromJson(String value) {
    return TransactionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () =>
          throw ArgumentError('tipe transaksi tidak dikenali: $value'),
    );
  }
}
