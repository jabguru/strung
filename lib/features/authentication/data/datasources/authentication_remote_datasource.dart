import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/authentication/data/models/login_response.dart';

abstract class AuthenticationRemoteDataSource {
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  });
}

class AuthenticationRemoteDataSourceImpl
    implements AuthenticationRemoteDataSource {
  final NetworkProvider _networkProvider;
  AuthenticationRemoteDataSourceImpl(this._networkProvider);

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _networkProvider.call(
      path: Endpoints.login,
      method: RequestMethod.post,
      body: {'email': email, 'password': password},
    );
    if ((response?.data as Map<String, dynamic>)['success'] as bool == true) {
      final login = LoginResponseModel.fromMap(
        response?.data['data'] as Map<String, dynamic>,
      );
      // Held in memory only, and sent with every request from here on.
      _networkProvider.updateToken(login.token);
      return login;
    }
    throw ApiError(
      errorMessage: 'Could not log you in. Please try again.',
      errorTitle: 'Login failed',
    );
  }
}
