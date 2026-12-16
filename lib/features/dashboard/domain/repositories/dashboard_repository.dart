import 'package:fpdart/fpdart.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/models/balance_response.dart';

abstract class DashboardRepository {
  Future<Either<Failure, BalanceResponseModel>> getBalance();
}
