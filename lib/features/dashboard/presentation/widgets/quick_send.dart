import 'package:flutter/material.dart';
import 'package:strung/features/dashboard/presentation/widgets/contact_item.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_section_title.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/space.dart';

class QuickSend extends StatelessWidget {
  const QuickSend({super.key});

  @override
  Widget build(BuildContext context) {
    final images = Assets.images;
    final size = context.eqR(60.0);
    final contacts = [
      (name: 'James', image: images.avatarJames, hasBadge: true),
      (name: 'Mathew', image: images.avatarMathew, hasBadge: true),
      (name: 'Mary', image: images.avatarMary, hasBadge: true),
      (name: 'Justin', image: images.avatarJustin, hasBadge: true),
      (name: 'Justin', image: images.avatarMary, hasBadge: false),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
          child: const DashboardSectionTitle('Quick Send'),
        ),
        VerticalSpacing(context.eqH(12.0)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: context.eqW(12.0),
            children: [
              ContactItem(
                name: 'Add',
                child: Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: images.quickSendAdd.svg(excludeFromSemantics: true),
                ),
              ),
              for (final contact in contacts)
                ContactItem(
                  name: contact.name,
                  child: DashboardAvatar(
                    image: contact.image,
                    size: size,
                    showBadge: contact.hasBadge,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
