import 'transaction_type.dart';

class Category {
  final int? id;
  final String name;
  final TransactionType type;

  Category({
    this.id,
    required this.name,
    required this.type,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      name: map['name'] as String,
      type: TransactionType.fromJson(map['type'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type.toJson(),
    };
  }

  Category copyWith({int? id, String? name, TransactionType? type}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
    );
  }
}