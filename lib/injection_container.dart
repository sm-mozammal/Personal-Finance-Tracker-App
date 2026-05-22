import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/api_endpoints.dart';
import 'core/error/error_mapper.dart';
import 'core/platform/network_info.dart';
import 'core/streams/app_event_bus.dart';
import 'core/sync/bloc/sync_bloc.dart';
import 'core/sync/sync_isolate.dart';
import 'core/sync/sync_queue.dart';
import 'core/sync/sync_service.dart';
import 'features/analytics/data/datasources/analytics_local_data_source.dart';
import 'features/analytics/data/repositories/analytics_repository_impl.dart';
import 'features/analytics/domain/repositories/analytics_repository.dart';
import 'features/analytics/domain/usecases/get_category_breakdown.dart';
import 'features/analytics/domain/usecases/get_trend.dart';
import 'features/analytics/presentation/bloc/analytics_bloc.dart';
import 'features/dashboard/data/datasources/summary_local_data_source.dart';
import 'features/dashboard/data/repositories/summary_repository_impl.dart';
import 'features/dashboard/domain/repositories/summary_repository.dart';
import 'features/dashboard/domain/usecases/get_summary.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/transaction/data/datasources/transaction_local_data_source.dart';
import 'features/transaction/data/repositories/transaction_repository_impl.dart';
import 'features/transaction/data/repositories/transaction_sync_endpoint.dart';
import 'features/transaction/domain/repositories/transaction_repository.dart';
import 'features/transaction/domain/usecases/add_transaction.dart';
import 'features/transaction/domain/usecases/delete_transaction.dart';
import 'features/transaction/domain/usecases/get_transactions.dart';
import 'features/transaction/presentation/bloc/transaction_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  await Hive.initFlutter();

  final transactionBox = await Hive.openBox<Map>(ApiEndpoints.transactionsBox);
  final syncQueueBox = await Hive.openBox<Map>(ApiEndpoints.syncQueueBox);

  sl
    ..registerLazySingleton<Box<Map>>(
      () => transactionBox,
      instanceName: ApiEndpoints.transactionsBox,
    )
    ..registerLazySingleton<Box<Map>>(
      () => syncQueueBox,
      instanceName: ApiEndpoints.syncQueueBox,
    );

  sl
    ..registerLazySingleton(() => Connectivity())
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()))
    ..registerLazySingleton(() => ErrorMapper())
    ..registerLazySingleton(() => AppEventBus())
    ..registerLazySingleton(
      () => SyncQueue(box: sl(instanceName: ApiEndpoints.syncQueueBox)),
    )
    ..registerLazySingleton(() => SyncIsolate());

  sl.registerLazySingleton<TransactionLocalDataSource>(
    () => TransactionLocalDataSourceImpl(
      sl(instanceName: ApiEndpoints.transactionsBox),
    ),
  );
  sl.registerLazySingleton<SyncEndpoint>(() => TransactionSyncEndpoint(sl()));
  sl.registerLazySingleton(
    () => SyncService(
      queue: sl(),
      isolate: sl(),
      networkInfo: sl(),
      errorMapper: sl(),
      eventBus: sl(),
      endpoint: sl<SyncEndpoint>(),
    ),
  );
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      localDataSource: sl(),
      syncQueue: sl(),
      errorMapper: sl(),
      eventBus: sl(),
    ),
  );

  sl.registerLazySingleton<SummaryLocalDataSource>(
    () => SummaryLocalDataSourceImpl(
      sl(instanceName: ApiEndpoints.transactionsBox),
    ),
  );
  sl.registerLazySingleton<SummaryRepository>(
    () => SummaryRepositoryImpl(localDataSource: sl(), errorMapper: sl()),
  );

  sl.registerLazySingleton<AnalyticsLocalDataSource>(
    () => AnalyticsLocalDataSourceImpl(
      sl(instanceName: ApiEndpoints.transactionsBox),
    ),
  );
  sl.registerLazySingleton<AnalyticsRepository>(
    () => AnalyticsRepositoryImpl(localDataSource: sl(), errorMapper: sl()),
  );

  sl
    ..registerFactory(() => GetTransactions(sl()))
    ..registerFactory(() => AddTransaction(sl()))
    ..registerFactory(() => DeleteTransaction(sl()))
    ..registerFactory(() => GetSummary(sl()))
    ..registerFactory(() => GetTrend(sl()))
    ..registerFactory(() => GetCategoryBreakdown(sl()));

  sl
    ..registerFactory(() => SyncBloc(syncService: sl(), networkInfo: sl()))
    ..registerFactory(
      () => TransactionBloc(
        getTransactions: sl(),
        addTransaction: sl(),
        deleteTransaction: sl(),
        eventBus: sl(),
      ),
    )
    ..registerFactory(() => DashboardBloc(getSummary: sl(), eventBus: sl()))
    ..registerFactory(
      () => AnalyticsBloc(
        getTrend: sl(),
        getCategoryBreakdown: sl(),
        eventBus: sl(),
      ),
    );
}
