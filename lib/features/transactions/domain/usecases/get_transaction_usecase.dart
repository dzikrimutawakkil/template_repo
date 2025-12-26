import 'package:financial_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:financial_tracker/features/transactions/domain/repositories/i_transaction_repository.dart';

class GetTransactionUsecase {
  final ITransactionRepository _repository;

  GetTransactionUsecase(this._repository);

  //same as invoke in kotlin
  Future<List<TransactionEntity>> call() {
    return _repository.getTransactions();
  }
}