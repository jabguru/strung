import 'package:equatable/equatable.dart';

class Failure extends Equatable {
  final String message;
  final String? title;
  const Failure({this.message = '', this.title});

  @override
  List<Object?> get props => [message, title];
}

/// The user is taken back to Login and told why, so this needs no message.
class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure({super.title, super.message});
}

/// The money may or may not have been sent.
class UnconfirmedTransferFailure extends Failure {
  const UnconfirmedTransferFailure()
    : super(
        title: "We couldn't confirm this transfer",
        message: 'Check your balance before trying again.',
      );
}

class BiometricFailure extends Failure {
  const BiometricFailure({required String super.title, required super.message});
}
