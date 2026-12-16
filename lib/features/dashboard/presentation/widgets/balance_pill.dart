import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_visibility_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/balance_dots.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/space.dart';

/// The balance on a colored background. Tapping it shows or hides the amount.
class BalancePill extends StatelessWidget {
  const BalancePill({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BalanceCubit>().state;
    final isVisible = context.watch<BalanceVisibilityCubit>().state;
    final hasFailed = state is BalanceError;
    final style = context.textTheme.bodyMedium
        .size(16.0)
        .lh(24.0 / 16.0)
        .c(AppColors.white);

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: hasFailed
              ? context.read<BalanceCubit>().getBalance
              : context.read<BalanceVisibilityCubit>().toggle,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.eqW(20.0),
                vertical: context.eqH(6.0),
              ),
              decoration: ShapeDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                shape: const StadiumBorder(),
              ),
              child: hasFailed
                  ? Text('Balance unavailable', style: style)
                  : Row(
                      children: [
                        Text('Balance:', style: style),
                        HorizontalSpacing(context.eqW(4.0)),
                        _buildResizing(
                          context,
                          child: switch (state) {
                            BalanceSuccess(:final balance) when isVisible => Text(
                              key: const ValueKey('balance'),
                              '₦${NumberFormat('#,##0', 'en').format(balance.truncate())}',
                              style: style.w600,
                            ),
                            _ => BalanceDots(
                              key: const ValueKey('dots'),
                              isLoading: state is! BalanceSuccess,
                              color: AppColors.white,
                              size: 4.0,
                              gap: 4.0,
                            ),
                          },
                        ),
                        HorizontalSpacing(context.eqW(8.0)),
                        (isVisible
                                ? Assets.images.eye
                                : Assets.images.eyeClosed)
                            .svg(
                              colorFilter: const ColorFilter.mode(
                                AppColors.mint,
                                BlendMode.srcIn,
                              ),
                              semanticsLabel: isVisible
                                  ? 'Hide balance'
                                  : 'Show balance',
                            ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// Fades between the balance and the dots while the pill eases to its new
  /// width. The fade needs a key on each child to tell them apart.
  Widget _buildResizing(BuildContext context, {required Widget child}) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);

    return ClipRect(
      child: AnimatedSize(
        duration: duration,
        curve: Curves.easeInOutCubic,
        child: SizedBox(
          // One line of text, so that the dots don't change the height.
          height: MediaQuery.textScalerOf(context).scale(16.0) * 1.5,
          child: AnimatedSwitcher(
            duration: duration,
            // The outgoing child is left out of the size, so that the pill
            // starts resizing right away instead of after the fade.
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                for (final child in previous)
                  Positioned.fill(
                    child: OverflowBox(
                      minWidth: 0.0,
                      maxWidth: double.infinity,
                      minHeight: 0.0,
                      child: child,
                    ),
                  ),
                ?current,
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
