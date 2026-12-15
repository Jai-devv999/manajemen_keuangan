class TransactionItem {
  final int? id;
  final int? transactionId;
  final String itemName;
  final int quantity;
  final int price;

  TransactionItem({
    this.id,
    this.transactionId,
    required this.itemName,
    required this.quantity,
    required this.price,
  });

  int get subtotal => quantity * price;

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      transactionId: map['transaction_id'] != null 
          ? int.parse(map['transaction_id'].toString()) 
          : null,
      itemName: map['item_name'] as String,
      quantity: int.parse(map['quantity'].toString()),
      price: int.parse(map['price'].toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      'item_name': itemName,
      'quantity': quantity,
      'price': price,
    };
  }

  TransactionItem copyWith({
    int? id,
    int? transactionId,
    String? itemName,
    int? quantity,
    int? price,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }
}