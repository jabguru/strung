import 'package:fpdart/fpdart.dart';
import 'package:strung/core/data/repositories/base_repository.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:strung/features/dashboard/data/models/balance_response.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl extends BaseRepository
    implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  DashboardRepositoryImpl({required this._remoteDataSource});

  @override
  Future<Either<Failure, BalanceResponseModel>> getBalance() =>
      handleRequest(() => _remoteDataSource.getBalance());
}
