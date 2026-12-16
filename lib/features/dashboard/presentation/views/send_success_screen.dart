import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/data/models/transaction.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/summary_row.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/util/format_naira.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/space.dart';

@RoutePage()
class SendSuccessScreen extends StatefulWidget {
  const SendSuccessScreen({
    required this.recipient,
    required this.transaction,
    super.key,
  });

  final RecipientModel recipient;
  final TransactionModel transaction;

  @override
  State<SendSuccessScreen> createState() => _SendSuccessScreenState();
}

class _SendSuccessScreenState extends State<SendSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  Animation<double>? _routeAnimation;
  var _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted || _routeAnimation != null) return;
    _routeAnimation = ModalRoute.of(context)?.animation
      ?..addListener(_startOnceVisible);
    _startOnceVisible();
  }

  /// Waits for the screen to have mostly slid in, or the badge would spring in
  /// before it can be seen.
  void _startOnceVisible() {
    if (_hasStarted || (_routeAnimation?.value ?? 1.0) < 0.5) return;
    _hasStarted = true;
    HapticFeedback.successNotification();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _routeAnimation?.removeListener(_startOnceVisible);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = formatNaira(widget.transaction.amount);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.eqW(16.0),
                    context.eqH(88.0),
                    context.eqW(16.0),
                    max(context.eqH(32.0), context.bottomPadding),
                  ),
                  child: Column(
                    children: [
                      _buildBadge(context),
                      VerticalSpacing(context.eqH(12.0)),
                      _buildRising(
                        from: 0.3,
                        to: 0.75,
                        child: _buildHeading(context, amount),
                      ),
                      VerticalSpacing(context.eqH(24.0)),
                      _buildRising(
                        from: 0.5,
                        to: 1.0,
                        child: _buildSummary(context, amount),
                      ),
                      VerticalSpacing(context.eqH(24.0)),
                      const Spacer(),
                      AppButton.primary(
                        text: 'Done',
                        onTap: () => context.router.popUntilRouteWithName(
                          HomeRoute.name,
                        ),
                      ),
                      VerticalSpacing(context.eqH(8.0)),
                      AppButton.secondary(
                        text: 'View receipt',
                        backgroundColor: AppColors.surfaceMuted,
                        foregroundColor: AppColors.textSecondary,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Grows slightly too big, then settles.
  Widget _buildBadge(BuildContext context) {
    return FadeTransition(
      opacity: _controller.drive(CurveTween(curve: const Interval(0.0, 0.2))),
      child: ScaleTransition(
        scale: _controller
            .drive(
              CurveTween(
                curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
              ),
            )
            .drive(Tween(begin: 0.4, end: 1.0)),
        child: Assets.images.transferSuccess.image(
          width: context.eqR(150.0),
          height: context.eqR(150.0),
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }

  /// Fades [child] in while it rises, during one part of the animation.
  Widget _buildRising({
    required double from,
    required double to,
    required Widget child,
  }) {
    final animation = _controller.drive(
      CurveTween(curve: Interval(from, to, curve: Curves.easeOutCubic)),
    );

    return AnimatedBuilder(
      animation: animation,
      child: FadeTransition(opacity: animation, child: child),
      builder: (context, child) => Transform.translate(
        offset: Offset(0.0, context.eqH(16.0) * (1.0 - animation.value)),
        child: child,
      ),
    );
  }

  Widget _buildHeading(BuildContext context, String amount) {
    final style = context.textTheme.bodyMedium.size(14.0).lh(20.0 / 14.0);

    return Column(
      children: [
        Text('Money sent!', style: style.w500.c(AppColors.success)),
        VerticalSpacing(context.eqH(4.0)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            amount,
            style: context.textTheme.headlineLarge
                ?.copyWith(letterSpacing: -0.8)
                .w800
                .lh(38.0 / 32.0)
                .c(AppColors.textPrimary),
          ),
        ),
        VerticalSpacing(context.eqH(8.0)),
        MergeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Text('Transfer to', style: style.c(AppColors.textTertiary)),
                HorizontalSpacing(context.eqW(8.0)),
                DashboardAvatar.network(
                  photoUrl: widget.recipient.photo,
                  size: context.eqR(20.0),
                  showBadge: false,
                ),
                HorizontalSpacing(context.eqW(4.0)),
                Text(
                  widget.recipient.name,
                  style: style.c(AppColors.textTertiary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context, String amount) {
    return Container(
      padding: EdgeInsets.all(context.eqR(16.0)),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(context.eqR(20.0)),
      ),
      child: Column(
        spacing: context.eqH(12.0),
        children: [
          SummaryRow(
            label: 'Transaction Ref',
            value: widget.transaction.reference,
          ),
          SummaryRow(label: 'Amount', value: amount),
          SummaryRow(label: 'Fee', value: formatNaira(widget.transaction.fee)),
          SummaryRow(
            label: 'Total',
            value: formatNaira(widget.transaction.total),
          ),
        ],
      ),
    );
  }
}
