import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/sales/data/datasources/sale_local_datasource.dart';
import '../../features/sales/data/datasources/sale_seed_datasource.dart';
import '../../features/sales/data/repositories/sale_repository_impl.dart';
import '../../features/sales/domain/repositories/sale_repository.dart';
import '../../features/sales/domain/services/sale_validator.dart';
import '../../features/sales/domain/usecases/sale_usecases.dart';
import '../../features/sales/presentation/controllers/dashboard_controller.dart';
import '../../features/sales/presentation/controllers/sales_controller.dart';
import '../security/password_hasher.dart';
import '../storage/key_value_storage.dart';
import '../utils/id_generator.dart';

/// Composition root: o único lugar que conhece as implementações concretas.
/// Todas as outras classes recebem abstrações pelo construtor.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // Core
  sl
    ..registerLazySingleton<KeyValueStorage>(() => SharedPreferencesStorage(prefs))
    ..registerLazySingleton<PasswordHasher>(() => Sha256PasswordHasher())
    ..registerLazySingleton<IdGenerator>(() => TimestampIdGenerator());

  // Auth
  sl
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        dataSource: sl(),
        hasher: sl(),
        idGenerator: sl(),
      ),
    )
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => SignUp(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => GetCurrentUser(sl()))
    ..registerLazySingleton(
      () => AuthController(
        signIn: sl(),
        signUp: sl(),
        signOut: sl(),
        getCurrentUser: sl(),
      ),
    );

  // Sales — banco de dados local no navegador, carregado no primeiro acesso
  // com os pedidos da planilha "(padronizado).xlsx" (assets/data/sales_seed.json).
  sl
    ..registerLazySingleton<SaleLocalDataSource>(() => SaleLocalDataSourceImpl(sl()))
    ..registerLazySingleton<SaleSeedDataSource>(() => AssetSaleSeedDataSource(rootBundle))
    ..registerLazySingleton<SaleRepository>(
      () => SaleRepositoryImpl(local: sl(), seed: sl(), idGenerator: sl()),
    )
    ..registerLazySingleton(() => const SaleValidator())
    ..registerLazySingleton(() => GetSales(sl()))
    ..registerLazySingleton(() => CreateSale(sl(), sl()))
    ..registerLazySingleton(() => UpdateSale(sl(), sl()))
    ..registerLazySingleton(() => DeleteSale(sl()))
    // Factory: uma instância nova por tela (descartada pelo Provider).
    ..registerFactory(
      () => SalesController(
        getSales: sl(),
        createSale: sl(),
        updateSale: sl(),
        deleteSale: sl(),
      ),
    )
    ..registerFactory(() => DashboardController(getSales: sl()));
}
