import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/data/models/transaction.dart';

abstract class DashboardRemoteDataSource {
  Future<UserModel> getUser();

  Future<List<RecipientModel>> getRecipients({String search = ''});

  Future<TransactionModel> transfer({
    required String recipientId,
    required double amount,
    required String pin,
    String description = '',
  });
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

  @override
  Future<List<RecipientModel>> getRecipients({String search = ''}) async {
    // Commas and dashes separate the parts of a search, so they can't be in
    // one.
    final words = search
        .toLowerCase()
        .replaceAll(RegExp('[@,-]'), ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();
    final response = await _networkProvider.call(
      path: Endpoints.users,
      method: RequestMethod.get,
      queryParams: {
        'type': 'customer',
        'isActive': true,
        'page': 1,
        // Enough to still find someone by full name among their namesakes.
        'limit': words.length > 1 ? 100 : 20,
        'sort': 'desc-createdAt',
        'fields': 'id,firstName,lastName,username,photo',
        if (words.isNotEmpty)
          'search': [
            for (final field in ['username', 'firstName', 'lastName'])
              '$field,${words.first}',
          ].join('-'),
      },
    );
    final data = response?.data;
    if (data is Map<String, dynamic> && data['status'] == 'success') {
      return [
        for (final user in data['data'] as List)
          RecipientModel.fromMap(user as Map<String, dynamic>),
      ].where((user) => _matches(user, words.skip(1))).take(20).toList();
    }
    throw ApiError(errorMessage: 'Could not load people. Please try again.');
  }

  /// The API looks for a single word, so the rest are checked here.
  bool _matches(RecipientModel user, Iterable<String> words) {
    final text = '${user.name} ${user.username}'.toLowerCase();
    return words.every(text.contains);
  }

  @override
  Future<TransactionModel> transfer({
    required String recipientId,
    required double amount,
    required String pin,
    String description = '',
  }) async {
    final response = await _networkProvider.call(
      path: Endpoints.transfer,
      method: RequestMethod.post,
      body: {
        'recipientId': recipientId,
        'amount': amount,
        if (description.isNotEmpty) 'description': description,
        'transactionPin': pin,
      },
    );
    final data = response?.data;
    if (data case {
      'status': 'success',
      'transaction': final Map<String, dynamic> transaction,
    }) {
      try {
        return TransactionModel.fromMap(transaction);
      } catch (_) {
        // Falls through: the money has gone, but there is no receipt to show.
      }
    }
    throw ApiError(
      errorMessage: 'Could not confirm this transfer.',
      mayHaveSucceeded: true,
    );
  }
}
