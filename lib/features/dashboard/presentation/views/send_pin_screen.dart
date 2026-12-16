import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/transfer_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/transfer_pin_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/number_keypad.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/app_back_button.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/loading/loading_overlay_extension.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:strung/global/widgets/toast.dart';

@RoutePage()
class SendPinScreen extends StatelessWidget {
  const SendPinScreen({
    required this.recipient,
    this.description = '',
    super.key,
  });

  final RecipientModel recipient;
  final String description;

  void _confirm(BuildContext context) {
    context.read<TransferCubit>().transfer(
      recipientId: recipient.id,
      amount: context.read<SendAmountCubit>().state.amount,
      pin: context.read<TransferPinCubit>().state,
      description: description,
    );
  }

  void _onStateChanged(BuildContext context, TransferState state) {
    if (state is TransferLoading) {
      context.showLoader();
      return;
    }
    context.hideLoader();
    switch (state) {
      case TransferInitial() || TransferLoading():
        break;
      case TransferSuccess(:final transaction):
        context.read<UserCubit>().refreshQuietly();
        // Nothing above Home is kept, so that a finished transfer can't be gone
        // back to.
        context.router.pushAndPopUntil(
          SendSuccessRoute(recipient: recipient, transaction: transaction),
          predicate: (route) => route.settings.name == HomeRoute.name,
        );
      case TransferError(:final title, :final message, :final isUnconfirmed):
        context.read<TransferPinCubit>().clear();
        if (isUnconfirmed) context.read<UserCubit>().refreshQuietly();
        showAppToast(
          context,
          type: isUnconfirmed ? ToastType.warning : ToastType.error,
          title: title ?? 'Transfer failed',
          description: message,
          duration: Duration(seconds: isUnconfirmed ? 10 : 4),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      // These live with the screen, so the PIN is forgotten on leaving it.
      providers: [
        BlocProvider(create: (_) => TransferPinCubit()),
        BlocProvider(
          create: (context) =>
              TransferCubit(repository: context.read<DashboardRepository>()),
        ),
      ],
      child: BlocConsumer<TransferCubit, TransferState>(
        listener: _onStateChanged,
        // The outcome must be seen, so there is no leaving before it arrives.
        builder: (context, state) => PopScope(
          canPop: state is! TransferLoading,
          child: _buildScreen(context),
        ),
      ),
    );
  }

  Widget _buildScreen(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.eqW(16.0),
                  vertical: context.eqH(6.0),
                ),
                child: const AppBackButton(
                  backgroundColor: AppColors.surfaceMuted,
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          context.eqW(16.0),
                          context.eqH(24.0),
                          context.eqW(16.0),
                          max(context.eqH(32.0), context.bottomPadding),
                        ),
                        child: BlocBuilder<TransferPinCubit, String>(
                          builder: _buildContent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String pin) {
    final cubit = context.read<TransferPinCubit>();
    final bodyStyle = context.textTheme.bodyMedium.size(14.0).lh(20.0 / 14.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Enter your transaction PIN',
          style: context.textTheme.headlineLarge
              ?.copyWith(letterSpacing: -0.8)
              .w800
              .lh(38.0 / 32.0)
              .c(AppColors.textPrimary),
        ),
        VerticalSpacing(context.eqH(8.0)),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Confirm this transfer of '),
              TextSpan(
                text: context.watch<SendAmountCubit>().state.formatted,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              TextSpan(text: ' to ${recipient.name}.'),
            ],
          ),
          style: bodyStyle.c(AppColors.textTertiary),
        ),
        VerticalSpacing(context.eqH(24.0)),
        _buildBoxes(context, pin),
        VerticalSpacing(context.eqH(16.0)),
        Text(
          'Forgot your transaction PIN?',
          style: bodyStyle.w500.c(AppColors.primary),
        ),
        VerticalSpacing(context.eqH(24.0)),
        const Spacer(flex: 38),
        Center(
          child: NumberKeypad(
            width: 274.0,
            keySize: 58.0,
            rowSpacing: 28.0,
            color: AppColors.textPrimary,
            keyColor: AppColors.surfaceMuted,
            deleteIcon: Assets.images.keypadDeleteThin,
            onDigit: cubit.addDigit,
            onDelete: cubit.deleteLast,
          ),
        ),
        VerticalSpacing(context.eqH(24.0)),
        const Spacer(flex: 8),
        AppButton.primary(
          text: 'Confirm transfer',
          isDisabled: !cubit.isComplete,
          onTap: () => _confirm(context),
        ),
      ],
    );
  }

  Widget _buildBoxes(BuildContext context, String pin) {
    return Semantics(
      label: 'PIN, ${pin.length} of ${TransferPinCubit.length} digits entered',
      liveRegion: true,
      excludeSemantics: true,
      child: Row(
        spacing: context.eqW(8.0),
        children: [
          for (var i = 0; i < TransferPinCubit.length; i++)
            _buildBox(
              context,
              isFilled: i < pin.length,
              // Nothing is outlined until typing starts.
              isNext: pin.isNotEmpty && i == pin.length,
            ),
        ],
      ),
    );
  }

  Widget _buildBox(
    BuildContext context, {
    required bool isFilled,
    required bool isNext,
  }) {
    final duration = context.motion(200);

    return AnimatedContainer(
      duration: duration,
      width: context.eqW(53.0),
      height: context.eqH(50.0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isNext ? AppColors.white : AppColors.surfaceMuted,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: isNext ? 1.0 : 0.0),
        ),
        borderRadius: BorderRadius.circular(context.eqR(16.0)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: AnimatedSwitcher(
          duration: duration,
          transitionBuilder: _buildPop,
          child: Text(
            isFilled ? '•' : '_',
            key: ValueKey(isFilled),
            style: isFilled
                ? const TextStyle(
                    fontFamily: FontFamily.sora,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w600,
                    height: 28.0 / 20.0,
                    letterSpacing: -0.2,
                    color: AppColors.textPrimary,
                  )
                : const TextStyle(
                    fontFamily: FontFamily.figtree,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w700,
                    height: 26.0 / 20.0,
                    letterSpacing: -0.2,
                    color: AppColors.strokeStrong,
                  ),
          ),
        ),
      ),
    );
  }

  /// Grows slightly too big, then settles.
  Widget _buildPop(Widget child, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: animation
            .drive(CurveTween(curve: Curves.easeOutBack))
            .drive(Tween(begin: 0.3, end: 1.0)),
        child: child,
      ),
    );
  }
}
