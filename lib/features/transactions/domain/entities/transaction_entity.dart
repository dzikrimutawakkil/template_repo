import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final int id;
  final String categoryName;
  final String categoryIcon;
  final String walletName;
  final double amount;
  final String description;
  final String date;

  const TransactionEntity({
    required this.id,
    required this.categoryName,
    required this.categoryIcon,
    required this.walletName,
    required this.amount,
    required this.description,
    required this.date,
  });

  @override
  List<Object?> get props => [id, amount, date, description, categoryName, categoryIcon, walletName];
}