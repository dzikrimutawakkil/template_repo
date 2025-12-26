import 'package:financial_tracker/features/transactions/data/data_sources/transaction_api_service.dart';
import 'package:financial_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:financial_tracker/features/transactions/domain/repositories/i_transaction_repository.dart';

class TransactionRepositoryImpl extends ITransactionRepository{
  final TransactionApiService apiService;

  TransactionRepositoryImpl(this.apiService);

  @override
  Future<void> addTransaction(Map<String, dynamic> transactionData) {
    try{
      apiService.createTransaction(transactionData);
      return Future.value();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<TransactionEntity>> getTransactions() async {
    try {
      final httpResponse = await apiService.getTransaction();
      return httpResponse;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  
}