import 'package:flutter/material.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/space.dart';

/// A label and its value, such as "Fee" and "₦0.00".
class SummaryRow extends StatelessWidget {
  const SummaryRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.bodyMedium.size(14.0).lh(20.0 / 14.0);

    return MergeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Both wrap if they have to, with large system text.
          Flexible(child: Text(label, style: style.c(AppColors.textTertiary))),
          HorizontalSpacing(context.eqW(8.0)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: style.w600.c(AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
