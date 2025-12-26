import 'package:financial_tracker/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:financial_tracker/features/transactions/domain/usecases/get_transaction_usecase.dart';
import 'package:financial_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:financial_tracker/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final AddTransactionUsecase _addTransactionUsecase;
  final GetTransactionUsecase _getTransactionUsecase;

  TransactionBloc(this._addTransactionUsecase, this._getTransactionUsecase):super(TransactionInitial()){
    on<AddTransactionEvent>((event, emit) async {
      emit(TransactionLoading());
      try {
        await _addTransactionUsecase(event.transactionData);
        emit(TransactionAddedSuccess());
      } catch (e) {
        emit(TransactionError(e.toString()));
      }
    });

    on<GetTransactionEvent>((event, emit) async {
      emit(TransactionLoading());
      try {
        final transactions = await _getTransactionUsecase();
        emit(TransactionLoaded(transactions));
      } catch (e) {
        emit(TransactionError(e.toString()));
      }
    });
  }

}