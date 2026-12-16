// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [HomeScreen]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeScreen();
    },
  );
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginScreen();
    },
  );
}

/// generated route for
/// [OnboardingScreen]
class OnboardingRoute extends PageRouteInfo<void> {
  const OnboardingRoute({List<PageRouteInfo>? children})
    : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const OnboardingScreen();
    },
  );
}

/// generated route for
/// [SendAmountScreen]
class SendAmountRoute extends PageRouteInfo<void> {
  const SendAmountRoute({List<PageRouteInfo>? children})
    : super(SendAmountRoute.name, initialChildren: children);

  static const String name = 'SendAmountRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SendAmountScreen();
    },
  );
}

/// generated route for
/// [SendMethodScreen]
class SendMethodRoute extends PageRouteInfo<void> {
  const SendMethodRoute({List<PageRouteInfo>? children})
    : super(SendMethodRoute.name, initialChildren: children);

  static const String name = 'SendMethodRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SendMethodScreen();
    },
  );
}

/// generated route for
/// [SendPinScreen]
class SendPinRoute extends PageRouteInfo<SendPinRouteArgs> {
  SendPinRoute({
    required RecipientModel recipient,
    String description = '',
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         SendPinRoute.name,
         args: SendPinRouteArgs(
           recipient: recipient,
           description: description,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'SendPinRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SendPinRouteArgs>();
      return SendPinScreen(
        recipient: args.recipient,
        description: args.description,
        key: args.key,
      );
    },
  );
}

class SendPinRouteArgs {
  const SendPinRouteArgs({
    required this.recipient,
    this.description = '',
    this.key,
  });

  final RecipientModel recipient;

  final String description;

  final Key? key;

  @override
  String toString() {
    return 'SendPinRouteArgs{recipient: $recipient, description: $description, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SendPinRouteArgs) return false;
    return recipient == other.recipient &&
        description == other.description &&
        key == other.key;
  }

  @override
  int get hashCode => recipient.hashCode ^ description.hashCode ^ key.hashCode;
}

/// generated route for
/// [SendRecipientScreen]
class SendRecipientRoute extends PageRouteInfo<void> {
  const SendRecipientRoute({List<PageRouteInfo>? children})
    : super(SendRecipientRoute.name, initialChildren: children);

  static const String name = 'SendRecipientRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SendRecipientScreen();
    },
  );
}

/// generated route for
/// [SendSuccessScreen]
class SendSuccessRoute extends PageRouteInfo<SendSuccessRouteArgs> {
  SendSuccessRoute({
    required RecipientModel recipient,
    required TransactionModel transaction,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         SendSuccessRoute.name,
         args: SendSuccessRouteArgs(
           recipient: recipient,
           transaction: transaction,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'SendSuccessRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SendSuccessRouteArgs>();
      return SendSuccessScreen(
        recipient: args.recipient,
        transaction: args.transaction,
        key: args.key,
      );
    },
  );
}

class SendSuccessRouteArgs {
  const SendSuccessRouteArgs({
    required this.recipient,
    required this.transaction,
    this.key,
  });

  final RecipientModel recipient;

  final TransactionModel transaction;

  final Key? key;

  @override
  String toString() {
    return 'SendSuccessRouteArgs{recipient: $recipient, transaction: $transaction, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SendSuccessRouteArgs) return false;
    return recipient == other.recipient &&
        transaction == other.transaction &&
        key == other.key;
  }

  @override
  int get hashCode => recipient.hashCode ^ transaction.hashCode ^ key.hashCode;
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}
