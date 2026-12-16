import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/models/transaction.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

class TransferCubit extends Cubit<TransferState> {
  final DashboardRepository _repository;
  TransferCubit({required this._repository}) : super(TransferInitial());

  Future<void> transfer({
    required String recipientId,
    required double amount,
    required String pin,
    String description = '',
  }) async {
    // A second tap must not send the money twice.
    if (state is TransferLoading || state is TransferSuccess) return;

    emit(TransferLoading());
    final res = await _repository.transfer(
      recipientId: recipientId,
      amount: amount,
      pin: pin,
      description: description,
    );
    if (isClosed) return;
    emit(
      res.fold(
        (failure) => switch (failure) {
          SessionExpiredFailure() => TransferInitial(),
          _ => TransferError(
            message: failure.message,
            title: failure.title,
            isUnconfirmed: failure is UnconfirmedTransferFailure,
          ),
        },
        (transaction) => TransferSuccess(transaction: transaction),
      ),
    );
  }
}

sealed class TransferState extends Equatable {
  const TransferState();
  @override
  List<Object?> get props => [];
}

final class TransferInitial extends TransferState {}

final class TransferLoading extends TransferState {}

final class TransferSuccess extends TransferState {
  final TransactionModel transaction;
  const TransferSuccess({required this.transaction});
  @override
  List<Object?> get props => [transaction];
}

final class TransferError extends TransferState {
  final String message;
  final String? title;

  /// Whether the money may have been sent anyway.
  final bool isUnconfirmed;

  const TransferError({
    required this.message,
    required this.title,
    this.isUnconfirmed = false,
  });

  @override
  List<Object?> get props => [message, title, isUnconfirmed];
}
