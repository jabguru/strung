import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/core/storage/secure_local_storage.dart';
import 'package:strung/core/storage/shared_pref_storage.dart';
import 'package:strung/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:strung/features/authentication/data/repositories/authentication_repository.dart';
import 'package:strung/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:strung/features/authentication/presentation/cubit/login_cubit.dart';
import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:strung/features/dashboard/data/datasources/sample_dashboard_datasource.dart';
import 'package:strung/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_visibility_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/global/widgets/loading/loading_overlay_provider.dart';

/// DI root. Storage/network first, then per-feature datasource -> repository
/// (dependency order), then BLoCs/Cubits. Sections are grouped with
/// `// ! FEATURE_NAME` banners — new-flutter-feature locates the last one to
/// learn where to insert new registrations. Keep this banner style intact.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoadingOverlayProvider()),

        RepositoryProvider<SharedPrefStorage>(
          create: (_) =>
              SharedPrefStorage(sharedPreferences: SharedPreferencesAsync()),
        ),
        RepositoryProvider<SecureLocalStorage>(
          create: (_) =>
              const SecureLocalStorage(storage: FlutterSecureStorage()),
        ),
        RepositoryProvider<NetworkProvider>(
          create: (_) => NetworkProviderImpl(isDebug: kDebugMode),
        ),

        // ! AUTHENTICATION
        RepositoryProvider<AuthenticationRemoteDataSource>(
          create: (ctx) =>
              AuthenticationRemoteDataSourceImpl(ctx.read<NetworkProvider>()),
        ),
        RepositoryProvider<AuthenticationRepository>(
          create: (ctx) => AuthenticationRepositoryImpl(
            remoteDataSource: ctx.read<AuthenticationRemoteDataSource>(),
          ),
        ),

        // ! DASHBOARD
        RepositoryProvider<DashboardRemoteDataSource>(
          // Once the balance endpoint is ready, use
          // DashboardRemoteDataSourceImpl(ctx.read<NetworkProvider>()).
          create: (_) => const SampleDashboardDataSource(),
        ),
        RepositoryProvider<DashboardRepository>(
          create: (ctx) => DashboardRepositoryImpl(
            remoteDataSource: ctx.read<DashboardRemoteDataSource>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) =>
                LoginCubit(repository: ctx.read<AuthenticationRepository>()),
          ),
          BlocProvider(
            create: (ctx) =>
                BalanceCubit(repository: ctx.read<DashboardRepository>()),
          ),
          BlocProvider(create: (_) => BalanceVisibilityCubit()),
          BlocProvider(create: (_) => SendAmountCubit()),
        ],
        child: child,
      ),
    );
  }
}
