import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/widgets/loading/loading_overlay_extension.dart';
import 'package:strung/global/widgets/toast.dart';

/// Goes back to Login when the session expires, from any screen.
class SessionHandler extends StatefulWidget {
  const SessionHandler({required this.router, required this.child, super.key});

  final AppRouter router;
  final Widget child;

  @override
  State<SessionHandler> createState() => _SessionHandlerState();
}

class _SessionHandlerState extends State<SessionHandler> {
  @override
  void initState() {
    super.initState();
    context.read<NetworkProvider>().setSessionTimeoutCallback(_logOut);
  }

  void _logOut() {
    if (!mounted) return;
    context.hideLoader();
    context.read<UserCubit>().reset();
    // Onboarding sits underneath, so that Login's back button still works.
    widget.router.replaceAll([const OnboardingRoute(), const LoginRoute()]);
    showAppToast(
      context,
      type: ToastType.error,
      title: 'Session expired',
      description: 'Please log in again to continue.',
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
