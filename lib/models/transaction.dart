import 'category.dart';
import 'transaction_item.dart';
import 'transaction_type.dart';

class Transaction {
  final int? id;
  final int categoryId;
  final TransactionType type;
  final String title;
  final int totalAmount;
  final DateTime transactionDate;
  final String? note;

  // Relasi opsional / nested
  final Category? category;
  final List<TransactionItem> items;

  Transaction({
    this.id,
    required this.categoryId,
    required this.type,
    required this.title,
    required this.totalAmount,
    required this.transactionDate,
    this.note,
    this.category,
    this.items = const [],
  });

  factory Transaction.fromMap(Map<String, dynamic> map) {
    final rawItems = map['transaction_items'] as List?;
    final itemsList = rawItems != null
        ? rawItems
              .map((i) => TransactionItem.fromMap(i as Map<String, dynamic>))
              .toList()
        : <TransactionItem>[];

    return Transaction(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      categoryId: int.parse(map['category_id'].toString()),
      type: TransactionType.fromJson(map['type'] as String),
      title: map['title'] as String,
      totalAmount: int.parse(map['total_amount'].toString()),
      transactionDate: DateTime.parse(map['transaction_date'] as String)
          .toLocal(),
      note: map['note'] as String?,
      category: map['categories'] != null
          ? Category.fromMap(map['categories'] as Map<String, dynamic>)
          : null,
      items: itemsList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category_id': categoryId,
      'type': type.toJson(),
      'title': title,
      'total_amount': totalAmount,
      'transaction_date': transactionDate.toUtc().toIso8601String(),
      'note': note,
    };
  }

  Transaction copyWith({
    int? id,
    int? categoryId,
    TransactionType? type,
    String? title,
    int? totalAmount,
    DateTime? transactionDate,
    String? note,
    Category? category,
    List<TransactionItem>? items,
  }) {
    return Transaction(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      title: title ?? this.title,
      totalAmount: totalAmount ?? this.totalAmount,
      transactionDate: transactionDate ?? this.transactionDate,
      note: note ?? this.note,
      category: category ?? this.category,
      items: items ?? this.items,
    );
  }
}
