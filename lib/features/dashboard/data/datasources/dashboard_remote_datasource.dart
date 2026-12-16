import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/authentication/data/models/user.dart';

abstract class DashboardRemoteDataSource {
  Future<UserModel> getUser();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final NetworkProvider _networkProvider;
  DashboardRemoteDataSourceImpl(this._networkProvider);

  @override
  Future<UserModel> getUser() async {
    final response = await _networkProvider.call(
      path: Endpoints.getUser,
      method: RequestMethod.get,
    );
    final data = response?.data;
    if (data is Map<String, dynamic> && data['status'] == 'success') {
      return UserModel.fromMap(data['user'] as Map<String, dynamic>);
    }
    throw ApiError(
      errorMessage: 'Could not load your balance. Please try again.',
      errorTitle: 'An error occurred!',
    );
  }
}
