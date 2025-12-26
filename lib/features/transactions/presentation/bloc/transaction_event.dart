import 'package:equatable/equatable.dart';

abstract class TransactionEvent extends Equatable{
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class GetTransactionEvent extends TransactionEvent{
  const GetTransactionEvent();
}

class AddTransactionEvent extends TransactionEvent{
  final Map<String, dynamic> transactionData;

  const AddTransactionEvent(this.transactionData);

  @override
  List<Object?> get props => [transactionData];
}