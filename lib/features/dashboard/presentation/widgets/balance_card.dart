import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/balance_dots.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:strung/global/widgets/toast.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({super.key});

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  static const _accountNumber = '1234567890';

  var _isHidden = false;

  Future<void> _copyAccountNumber() async {
    await Clipboard.setData(const ClipboardData(text: _accountNumber));
    if (!mounted) return;
    showAppToast(
      context,
      type: ToastType.success,
      title: 'Account number copied',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // The rest of the 64px top space is the balance toggle's tap area.
      padding: EdgeInsets.fromLTRB(
        context.eqW(16.0),
        context.eqH(46.0),
        context.eqW(16.0),
        context.eqH(16.0),
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(context.eqR(32.0)),
      ),
      child: Column(
        children: [
          _buildToggle(context),
          // Tall enough for every state, so switching never moves the page.
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: context.eqH(46.0)),
            child: Center(
              heightFactor: 1.0,
              child: BlocBuilder<BalanceCubit, BalanceState>(
                builder: (context, state) => switch (state) {
                  BalanceInitial() ||
                  BalanceLoading() => const BalanceDots(isLoading: true),
                  BalanceError() => TextButton(
                    onPressed: () => context.read<BalanceCubit>().getBalance(),
                    child: const Text("Couldn't load balance. Try again"),
                  ),
                  BalanceSuccess() when _isHidden => const BalanceDots(),
                  BalanceSuccess(:final balance) => _buildBalance(
                    context,
                    balance,
                  ),
                },
              ),
            ),
          ),
          _buildAccountNumber(context),
          VerticalSpacing(context.eqH(38.0)),
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  text: 'Add',
                  fontSize: 18.0,
                  icon: Assets.images.plus.svg(excludeFromSemantics: true),
                  backgroundColor: AppColors.surfaceMuted,
                  foregroundColor: AppColors.textSecondary,
                  onTap: () {},
                ),
              ),
              HorizontalSpacing(context.eqW(12.0)),
              Expanded(
                child: AppButton.primary(
                  text: 'Send',
                  fontSize: 18.0,
                  icon: Assets.images.arrowUpRight.svg(
                    excludeFromSemantics: true,
                  ),
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context) =>
      context.textTheme.bodyMedium.size(13.0).lh(18.0 / 13.0);

  Widget _buildToggle(BuildContext context) {
    final icon = _isHidden ? Assets.images.eyeClosed : Assets.images.eye;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _isHidden = !_isHidden),
          child: Padding(
            padding: EdgeInsets.only(
              top: context.eqH(18.0),
              bottom: context.eqH(8.0),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Text(
                    'Account balance',
                    style: _labelStyle(context).w500
                        .c(AppColors.textPlaceholder),
                  ),
                  HorizontalSpacing(context.eqW(8.0)),
                  icon.svg(
                    semanticsLabel: _isHidden ? 'Show balance' : 'Hide balance',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalance(BuildContext context, double balance) {
    final parts = balance.abs().toStringAsFixed(2).split('.');
    final whole = NumberFormat('#,##0', 'en').format(int.parse(parts.first));
    const base = TextStyle(fontFamily: FontFamily.sora);

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '${balance < 0 ? '-' : ''}₦$whole',
            style: base.copyWith(
              fontSize: 36.0,
              fontWeight: FontWeight.w800,
              height: 44.0 / 36.0,
              letterSpacing: -1.0,
              color: AppColors.textPrimary,
            ),
          ),
          HorizontalSpacing(context.eqW(2.0)),
          Text(
            '.${parts.last}',
            style: base.copyWith(
              fontSize: 20.0,
              fontWeight: FontWeight.w600,
              height: 28.0 / 20.0,
              letterSpacing: -0.2,
              color: AppColors.textPlaceholder,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountNumber(BuildContext context) {
    final style = _labelStyle(context);

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _copyAccountNumber,
          child: Padding(
            padding: EdgeInsets.only(
              top: context.eqH(14.0),
              bottom: context.eqH(10.0),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.eqW(12.0),
                  vertical: context.eqH(4.0),
                ),
                decoration: const ShapeDecoration(
                  color: AppColors.surfaceSubtle,
                  shape: StadiumBorder(),
                ),
                child: Row(
                  children: [
                    Text(
                      'Account number:',
                      style: style.w400.c(AppColors.textPlaceholder),
                    ),
                    HorizontalSpacing(context.eqW(4.0)),
                    Text(
                      _accountNumber,
                      style: style.w500.c(AppColors.textSecondary),
                    ),
                    HorizontalSpacing(context.eqW(8.0)),
                    Assets.images.copy.svg(semanticsLabel: 'Copy'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
