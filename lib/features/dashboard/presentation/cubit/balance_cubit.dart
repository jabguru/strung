import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

class BalanceCubit extends Cubit<BalanceState> {
  final DashboardRepository _repository;
  BalanceCubit({required DashboardRepository repository})
    : _repository = repository,
      super(BalanceInitial());

  Future<void> getBalance() async {
    if (state is BalanceLoading) return;

    emit(BalanceLoading());
    final res = await _repository.getBalance();
    res.fold(
      (failure) =>
          emit(BalanceError(message: failure.message, title: failure.title)),
      (data) => emit(BalanceSuccess(balance: data.balance)),
    );
  }
}

sealed class BalanceState extends Equatable {
  const BalanceState();
  @override
  List<Object?> get props => [];
}

final class BalanceInitial extends BalanceState {}

final class BalanceLoading extends BalanceState {}

final class BalanceSuccess extends BalanceState {
  final double balance;
  const BalanceSuccess({required this.balance});
  @override
  List<Object?> get props => [balance];
}

final class BalanceError extends BalanceState {
  final String message;
  final String? title;
  const BalanceError({required this.message, required this.title});
  @override
  List<Object?> get props => [message, title];
}
