import 'package:fpdart/fpdart.dart';
import 'package:strung/core/data/repositories/base_repository.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/data/models/transaction.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl extends BaseRepository
    implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  DashboardRepositoryImpl({required this._remoteDataSource});

  @override
  Future<Either<Failure, UserModel>> getUser() =>
      handleRequest(() => _remoteDataSource.getUser());

  @override
  Future<Either<Failure, List<RecipientModel>>> getRecipients({
    String search = '',
  }) => handleRequest(() => _remoteDataSource.getRecipients(search: search));

  @override
  Future<Either<Failure, TransactionModel>> transfer({
    required String recipientId,
    required double amount,
    required String pin,
    String description = '',
  }) => handleRequest(
    () => _remoteDataSource.transfer(
      recipientId: recipientId,
      amount: amount,
      pin: pin,
      description: description,
    ),
    onError: (error) => Left(
      error.mayHaveSucceeded
          ? const UnconfirmedTransferFailure()
          : error.errorCode == 'SESSION_TIMEOUT'
          ? const SessionExpiredFailure()
          : Failure(message: error.errorMessage, title: error.errorTitle),
    ),
  );
}
