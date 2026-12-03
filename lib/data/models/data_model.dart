import 'dart:ui';


class ItemModel {
  late double amount;
  final String title;
  final Color color;

  ItemModel({
    required this.title,
    required this.amount,
    required this.color
  });

  ItemModel copyWith({
    double? amount,
    String? title,
    Color? color
  }) {
    return ItemModel(
        title: title ?? this.title,
        color: color ?? this.color,
        amount: amount ?? this.amount
    );
  }
}