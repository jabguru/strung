import 'package:fpdart/fpdart.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/data/models/transaction.dart';

abstract class DashboardRepository {
  Future<Either<Failure, UserModel>> getUser();

  /// The newest customers, or those matching [search] by name or username.
  Future<Either<Failure, List<RecipientModel>>> getRecipients({
    String search = '',
  });

  /// Sends [amount] naira. Fails with an [UnconfirmedTransferFailure] when the
  /// money may have been sent anyway.
  Future<Either<Failure, TransactionModel>> transfer({
    required String recipientId,
    required double amount,
    required String pin,
    String description = '',
  });
}
