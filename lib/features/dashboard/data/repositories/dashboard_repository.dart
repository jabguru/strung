import 'package:fpdart/fpdart.dart';
import 'package:strung/core/data/repositories/base_repository.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl extends BaseRepository
    implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  DashboardRepositoryImpl({required this._remoteDataSource});

  @override
  Future<Either<Failure, UserModel>> getUser() =>
      handleRequest(() => _remoteDataSource.getUser());
}
