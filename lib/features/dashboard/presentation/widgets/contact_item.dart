import 'package:flutter/material.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/pressable.dart';
import 'package:strung/global/widgets/space.dart';

/// A 60px picture with a name under it, for rows that scroll sideways.
class ContactItem extends StatelessWidget {
  const ContactItem({
    required this.name,
    required this.child,
    this.onTap,
    super.key,
  });

  final String name;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Pressable(
          onTap: onTap,
          child: SizedBox(
            width: context.eqR(60.0),
            child: Column(
              children: [
                child,
                VerticalSpacing(context.eqH(5.0)),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium.w500
                      .size(14.0)
                      .c(AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
