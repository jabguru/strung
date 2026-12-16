import 'package:fpdart/fpdart.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/models/user.dart';

abstract class DashboardRepository {
  Future<Either<Failure, UserModel>> getUser();
}
