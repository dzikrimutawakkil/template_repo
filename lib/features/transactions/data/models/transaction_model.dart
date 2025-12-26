import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required int id,
    required String categoryName,
    required String categoryIcon,
    required String walletName,
    required double amount,
    required String description,
    required String date, 
  }) : super(
          id: id,
          categoryName: categoryName,
          categoryIcon: categoryIcon,
          walletName: walletName,
          amount: amount,
          description: description,
          date: date,
        );

  factory TransactionModel.fromJson(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? 0,
      // 1. Nested Objects: Use map['category']['name']
      categoryName: map['category']?['name'] ?? 'Unknown',
      categoryIcon: map['category']?['icon'] ?? 'help_outline',
      walletName: map['wallet']?['name'] ?? 'Unknown',
      
      amount: double.tryParse(map['amount'].toString()) ?? 0.0,
      
      description: map['description'] ?? '',
      date: map['transaction_date'] ?? '', 
    );
  }
}