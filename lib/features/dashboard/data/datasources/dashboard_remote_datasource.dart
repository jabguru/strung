import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/dashboard/data/models/balance_response.dart';

abstract class DashboardRemoteDataSource {
  Future<BalanceResponseModel> getBalance();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final NetworkProvider _networkProvider;
  DashboardRemoteDataSourceImpl(this._networkProvider);

  @override
  Future<BalanceResponseModel> getBalance() async {
    final response = await _networkProvider.call(
      path: Endpoints.getBalance,
      method: RequestMethod.get,
    );
    if ((response?.data as Map<String, dynamic>)['success'] as bool == true) {
      return BalanceResponseModel.fromMap(
        response?.data['data'] as Map<String, dynamic>,
      );
    }
    throw ApiError(
      errorMessage: 'Could not load your balance. Please try again.',
      errorTitle: 'An error occurred!',
    );
  }
}
