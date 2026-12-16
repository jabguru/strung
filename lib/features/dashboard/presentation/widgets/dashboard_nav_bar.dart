import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';

/// Only Home exists so far; the other tabs do nothing.
class DashboardNavBar extends StatelessWidget {
  const DashboardNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.eqW(291.0),
      height: context.eqR(68.0),
      padding: EdgeInsets.all(context.eqR(4.0)),
      decoration: const ShapeDecoration(
        color: AppColors.textPrimary,
        shape: StadiumBorder(),
      ),
      child: Row(
        children: [
          _buildTab(context, 'Home', Assets.images.navHome, isSelected: true),
          _buildTab(context, 'Activity', Assets.images.navActivity),
          _buildTab(context, 'Apps', Assets.images.navApps),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    String label,
    SvgGenImage icon, {
    bool isSelected = false,
  }) {
    final style = context.textTheme.bodyMedium
        .size(12.0)
        .lh(16.0 / 12.0)
        ?.copyWith(letterSpacing: 0.2);

    return Expanded(
      child: Semantics(
        selected: isSelected,
        child: Container(
          height: double.infinity,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: isSelected ? AppColors.primary : null,
            shape: const StadiumBorder(),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              spacing: 2.0,
              children: [
                SizedBox.square(
                  dimension: 28.0,
                  child: Center(child: icon.svg(excludeFromSemantics: true)),
                ),
                Text(
                  label,
                  style: isSelected
                      ? style.w600.c(AppColors.white)
                      : style.w500.c(AppColors.textPlaceholder),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
