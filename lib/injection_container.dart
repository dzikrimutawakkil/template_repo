import 'package:financial_tracker/features/transactions/data/data_sources/transaction_api_service.dart';
import 'package:financial_tracker/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:financial_tracker/features/transactions/domain/repositories/i_transaction_repository.dart';
import 'package:financial_tracker/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:financial_tracker/features/transactions/domain/usecases/get_transaction_usecase.dart';
import 'package:financial_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

final sl = GetIt.instance;

Future<void> initializeDependecies() async {
  // ===== External =====
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton(() => http.Client());


  // ===== Features =====

  // ===== Transaction Feature =====
  // Data Sources
  sl.registerLazySingleton<TransactionApiService>(
      () => TransactionApiServiceImpl(client: sl()));
  // Repositories
  sl.registerLazySingleton<ITransactionRepository>(
      () => TransactionRepositoryImpl(sl()));
  // Usecases
  sl.registerLazySingleton(() => AddTransactionUsecase(sl()));
  sl.registerLazySingleton(() => GetTransactionUsecase(sl()));

  //BloC
  sl.registerLazySingleton(() => TransactionBloc(sl(), sl()));

  // ===== End of Transaction Feature =====
  
}