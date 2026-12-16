import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/amount_keypad.dart';
import 'package:strung/features/dashboard/presentation/widgets/balance_pill.dart';
import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/app_back_button.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:strung/global/widgets/toast.dart';

@RoutePage()
class SendAmountScreen extends StatelessWidget {
  const SendAmountScreen({super.key});

  void _continue(BuildContext context) {
    final amount = context.read<SendAmountCubit>().state.amount;
    final balance = context.read<BalanceCubit>().state;
    if (balance is BalanceSuccess && amount > balance.balance) {
      showAppToast(context, type: ToastType.error, title: 'Not enough balance');
      return;
    }
    context.router.push(const SendMethodRoute());
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SendAmountCubit>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          context.eqW(16.0),
                          context.eqH(64.0),
                          context.eqW(16.0),
                          max(context.eqH(32.0), context.bottomPadding),
                        ),
                        child: BlocBuilder<SendAmountCubit, SendAmountState>(
                          builder: (context, state) => Column(
                            children: [
                              _buildAmount(context, state),
                              VerticalSpacing(context.eqH(12.0)),
                              const BalancePill(),
                              VerticalSpacing(context.eqH(24.0)),
                              const Spacer(flex: 108),
                              AmountKeypad(
                                onDigit: cubit.addDigit,
                                onPoint: cubit.addPoint,
                                onDelete: cubit.deleteLast,
                              ),
                              VerticalSpacing(context.eqH(24.0)),
                              const Spacer(flex: 44),
                              AppButton.primary(
                                text: 'Continue',
                                fontSize: 18.0,
                                backgroundColor: AppColors.white,
                                foregroundColor: AppColors.textPrimary,
                                isDisabled: state.amount == 0.0,
                                onTap: () => _continue(context),
                              ),
                            ],
                          ),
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

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.eqW(16.0),
        vertical: context.eqH(6.0),
      ),
      child: Row(
        children: [
          const AppBackButton(),
          Expanded(
            child: Text(
              'Send Money',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium.w500
                  .size(14.0)
                  .c(AppColors.white),
            ),
          ),
          // As wide as the back button, to keep the title centered.
          HorizontalSpacing(context.eqR(40.0)),
        ],
      ),
    );
  }

  Widget _buildAmount(BuildContext context, SendAmountState state) {
    const base = TextStyle(fontFamily: FontFamily.sora);
    final decimalStyle = base.copyWith(
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      height: 28.0 / 20.0,
      letterSpacing: -0.2,
      color: AppColors.primary200,
    );

    return Semantics(
      label: '₦${state.whole}${state.typedDecimals}${state.untypedDecimals}',
      liveRegion: true,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: context.eqW(4.0),
          children: [
            Text(
              '₦',
              style: base.copyWith(
                fontSize: 36.0,
                fontWeight: FontWeight.w700,
                height: 44.0 / 36.0,
                letterSpacing: -1.0,
                color: AppColors.mint,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: context.eqW(4.0),
              children: [
                Text(
                  state.whole,
                  style: base.copyWith(
                    fontSize: 40.0,
                    fontWeight: FontWeight.w700,
                    height: 48.0 / 40.0,
                    letterSpacing: -1.2,
                    color: AppColors.white,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: state.typedDecimals,
                        style: const TextStyle(color: AppColors.white),
                      ),
                      TextSpan(text: state.untypedDecimals),
                    ],
                  ),
                  style: decimalStyle,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
