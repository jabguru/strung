import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/authentication/domain/repositories/authentication_repository.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthenticationRepository _repository;
  LoginCubit({required AuthenticationRepository repository})
    : _repository = repository,
      super(LoginInitial());

  Future<void> login({required String email, required String password}) async {
    if (state is LoginLoading) return;

    emit(LoginLoading());
    final res = await _repository.login(email: email, password: password);
    res.fold(
      (failure) =>
          emit(LoginError(message: failure.message, title: failure.title)),
      (_) => emit(LoginSuccess()),
    );
  }
}

sealed class LoginState extends Equatable {
  const LoginState();
  @override
  List<Object?> get props => [];
}

final class LoginInitial extends LoginState {}

final class LoginLoading extends LoginState {}

final class LoginSuccess extends LoginState {}

final class LoginError extends LoginState {
  final String message;
  final String? title;
  const LoginError({required this.message, required this.title});
  @override
  List<Object?> get props => [message, title];
}
