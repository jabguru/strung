import 'package:flutter/material.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/pressable.dart';
import 'package:strung/global/widgets/space.dart';

/// Someone's picture, name and username or account.
class PersonTile extends StatelessWidget {
  const PersonTile({
    required this.avatar,
    required this.name,
    required this.detail,
    this.onTap,
    super.key,
  });

  final Widget avatar;
  final String name;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.bodyMedium;

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Pressable(
          onTap: onTap,
          child: Row(
            children: [
              avatar,
              HorizontalSpacing(context.eqW(12.0)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: style.w600
                          .size(16.0)
                          .lh(24.0 / 16.0)
                          .c(AppColors.textPrimary),
                    ),
                    VerticalSpacing(context.eqH(2.0)),
                    Text(
                      detail,
                      style: style
                          .size(13.0)
                          .lh(18.0 / 13.0)
                          .c(AppColors.textPlaceholder),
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
}
