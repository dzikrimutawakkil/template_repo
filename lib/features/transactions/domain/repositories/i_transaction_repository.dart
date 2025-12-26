import 'package:financial_tracker/features/transactions/domain/entities/transaction_entity.dart';

abstract class ITransactionRepository {
  Future<void> addTransaction(Map<String, dynamic> transactionData);
Future<List<TransactionEntity>> getTransactions();}