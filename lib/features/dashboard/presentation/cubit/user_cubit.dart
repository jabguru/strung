import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

/// The person logged in, along with their balance.
class UserCubit extends Cubit<UserState> {
  final DashboardRepository _repository;
  UserCubit({required this._repository}) : super(UserInitial());

  /// Goes up when a newer change makes the response on its way out of date.
  var _version = 0;

  void setUser(UserModel user) {
    _version++;
    emit(UserSuccess(user: user));
  }

  void reset() {
    _version++;
    emit(UserInitial());
  }

  Future<void> getUser() async {
    if (state is UserLoading) return;

    final version = ++_version;
    emit(UserLoading(user: state.user));
    final res = await _repository.getUser();
    if (isClosed || version != _version) return;
    res.fold(
      (failure) => emit(
        UserError(
          message: failure.message,
          title: failure.title,
          user: state.user,
        ),
      ),
      (user) => emit(UserSuccess(user: user)),
    );
  }

  /// Like [getUser], but what is already shown stays until the response
  /// arrives, or for good if it fails.
  Future<void> refreshQuietly() async {
    if (state is! UserSuccess) return getUser();

    final version = ++_version;
    final res = await _repository.getUser();
    if (isClosed || version != _version) return;
    res.fold((_) {}, (user) => emit(UserSuccess(user: user)));
  }
}

sealed class UserState extends Equatable {
  const UserState({this.user});

  /// The last known details, kept while they reload.
  final UserModel? user;

  @override
  List<Object?> get props => [user];
}

final class UserInitial extends UserState {}

final class UserLoading extends UserState {
  const UserLoading({super.user});
}

final class UserSuccess extends UserState {
  const UserSuccess({required UserModel super.user});

  double get balance => user!.balance;
}

final class UserError extends UserState {
  final String message;
  final String? title;
  const UserError({required this.message, required this.title, super.user});
  @override
  List<Object?> get props => [message, title, user];
}
