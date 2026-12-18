import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/contacts_local_datasource.dart';
import '../../data/datasources/contacts_remote_datasource.dart';
import '../../data/datasources/database_helper.dart';
import '../../data/repositories/contacts_repository_impl.dart';
import '../../data/sync/sync_manager.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../../domain/usecases/contacts_usecases.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';

final sl = GetIt.instance;

Future<void> initDependencyInjection() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<Dio>(() => Dio());

  // Core
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );
  sl.registerLazySingleton<DioClient>(
    () => DioClient(dio: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<DatabaseHelper>(
    () => DatabaseHelper.instance,
  );
  sl.registerLazySingleton<ContactsLocalDataSource>(
    () => ContactsLocalDataSourceImpl(dbHelper: sl()),
  );
  sl.registerLazySingleton<ContactsRemoteDataSource>(
    () => ContactsRemoteDataSourceImpl(dioClient: sl()),
  );

  // Sync Manager
  sl.registerLazySingleton<SyncManager>(
    () => SyncManager(
      localDataSource: sl(),
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Repository
  sl.registerLazySingleton<ContactsRepository>(
    () => ContactsRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
      networkInfo: sl(),
      syncManager: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetContactsUseCase(sl()));
  sl.registerLazySingleton(() => SearchContactsUseCase(sl()));
  sl.registerLazySingleton(() => CreateContactUseCase(sl()));
  sl.registerLazySingleton(() => UpdateContactUseCase(sl()));
  sl.registerLazySingleton(() => DeleteContactUseCase(sl()));
  sl.registerLazySingleton(() => SyncContactsUseCase(sl()));
}
