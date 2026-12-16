import 'package:flutter/material.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';

class DashboardSectionTitle extends StatelessWidget {
  const DashboardSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: context.textTheme.titleMedium.w700
            .size(16.0)
            .ls(0.0)
            .lh(24.0 / 16.0)
            .c(AppColors.textPrimary),
      ),
    );
  }
}
