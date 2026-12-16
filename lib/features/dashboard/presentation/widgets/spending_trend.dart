import 'package:flutter/material.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_section_title.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/space.dart';

/// Sample amounts. Only Month's come from the design.
enum _Period {
  week('Week', moneyIn: '₦450,000', moneyOut: '₦120,000'),
  month('Month', moneyIn: '₦2,000,000', moneyOut: '₦850,000'),
  year('Year', moneyIn: '₦18,500,000', moneyOut: '₦9,240,000');

  const _Period(this.label, {required this.moneyIn, required this.moneyOut});

  final String label;
  final String moneyIn;
  final String moneyOut;
}

class SpendingTrend extends StatefulWidget {
  const SpendingTrend({super.key});

  @override
  State<SpendingTrend> createState() => _SpendingTrendState();
}

class _SpendingTrendState extends State<SpendingTrend> {
  var _selected = _Period.month;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DashboardSectionTitle('Spending Trend'),
        VerticalSpacing(context.eqH(12.0)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.eqW(12.0),
            vertical: context.eqH(12.0),
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(context.eqR(20.0)),
          ),
          child: Column(
            children: [
              _buildSwitcher(context),
              VerticalSpacing(context.eqH(8.0)),
              Row(
                children: [
                  Expanded(
                    child: _buildAmount(
                      context,
                      label: 'Money in',
                      amount: _selected.moneyIn,
                      icon: Assets.images.moneyIn,
                      iconBackground: AppColors.success50,
                    ),
                  ),
                  HorizontalSpacing(context.eqW(8.0)),
                  Expanded(
                    child: _buildAmount(
                      context,
                      label: 'Money out',
                      amount: _selected.moneyOut,
                      icon: Assets.images.moneyOut,
                      iconBackground: AppColors.danger50,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSwitcher(BuildContext context) {
    return Container(
      decoration: const ShapeDecoration(
        color: AppColors.surfaceMuted,
        shape: StadiumBorder(),
      ),
      padding: EdgeInsets.symmetric(horizontal: context.eqW(4.0)),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: context.eqH(4.0)),
              child: AnimatedAlign(
                duration: context.motion(250),
                curve: Curves.easeInOutCubic,
                // From -1 for the first period to 1 for the last.
                alignment: Alignment(
                  2.0 * _selected.index / (_Period.values.length - 1) - 1.0,
                  0.0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1.0 / _Period.values.length,
                  heightFactor: 1.0,
                  child: const DecoratedBox(
                    decoration: ShapeDecoration(
                      color: AppColors.white,
                      shape: StadiumBorder(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final period in _Period.values)
                Expanded(child: _buildPeriod(context, period)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriod(BuildContext context, _Period period) {
    final isSelected = period == _selected;
    final style = context.textTheme.bodyMedium
        .size(12.0)
        .lh(16.0 / 12.0)
        ?.copyWith(letterSpacing: 0.2);

    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selected = period),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: context.eqH(4.0)),
          child: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(vertical: context.eqH(8.0)),
            child: AnimatedDefaultTextStyle(
              duration: context.motion(250),
              style: (isSelected
                  ? style.w700.c(AppColors.primary)
                  : style.w500.c(AppColors.textPlaceholder))!,
              child: Text(period.label),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmount(
    BuildContext context, {
    required String label,
    required String amount,
    required SvgGenImage icon,
    required Color iconBackground,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.eqW(16.0),
        vertical: context.eqH(12.0),
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(context.eqR(20.0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: context.eqR(24.0),
                height: context.eqR(24.0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                // The exported arrows lie on their side.
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Transform.flip(
                    flipX: true,
                    child: icon.svg(excludeFromSemantics: true),
                  ),
                ),
              ),
              HorizontalSpacing(context.eqW(8.0)),
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.bodyMedium.w500
                      .size(13.0)
                      .lh(18.0 / 13.0)
                      .c(AppColors.textTertiary),
                ),
              ),
            ],
          ),
          VerticalSpacing(context.eqH(16.0)),
          AnimatedSwitcher(
            duration: context.motion(250),
            // One after the other, so that they don't show through each other.
            switchInCurve: const Interval(0.5, 1.0),
            switchOutCurve: const Interval(0.5, 1.0),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.centerLeft,
              children: [...previous, ?current],
            ),
            child: FittedBox(
              key: ValueKey(amount),
              fit: BoxFit.scaleDown,
              child: Text(
                amount,
                style: context.textTheme.titleMedium.w700
                    .size(16.0)
                    .ls(0.0)
                    .lh(24.0 / 16.0)
                    .c(AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
