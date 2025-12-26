import 'package:financial_tracker/features/transactions/domain/repositories/i_transaction_repository.dart';

class AddTransactionUsecase {
  final ITransactionRepository repository;

  AddTransactionUsecase(this.repository);

  Future<void> call(Map<String, dynamic> transactionData) {
    return repository.addTransaction(transactionData);
  }
}