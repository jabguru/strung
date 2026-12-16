import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:strung/features/dashboard/data/models/balance_response.dart';

/// Stands in for [DashboardRemoteDataSourceImpl] until the balance endpoint is
/// ready. Swap them in `app_providers.dart`.
class SampleDashboardDataSource implements DashboardRemoteDataSource {
  const SampleDashboardDataSource();

  @override
  Future<BalanceResponseModel> getBalance() async {
    // Long enough to see the loading state.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    return const BalanceResponseModel(balance: 2000000.50);
  }
}
