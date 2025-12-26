import 'package:equatable/equatable.dart';
import 'package:financial_tracker/features/transactions/domain/entities/transaction_entity.dart';

abstract class TransactionState extends Equatable {
  final List<TransactionEntity> transactions;
  final String? errorMessage;

  const TransactionState({this.transactions = const [], this.errorMessage});

  @override
  List<Object?> get props => [transactions, errorMessage];
}

class TransactionInitial extends TransactionState {
  const TransactionInitial() : super();
}

class TransactionLoading extends TransactionState {
  const TransactionLoading() : super();
}

class TransactionLoaded extends TransactionState {
  const TransactionLoaded(List<TransactionEntity> transactions)
      : super(transactions: transactions);
}

class TransactionError extends TransactionState {
  const TransactionError(String errorMessage)
      : super(errorMessage: errorMessage);
}

class TransactionAddedSuccess extends TransactionState {
  const TransactionAddedSuccess() : super();
}