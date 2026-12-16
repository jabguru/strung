import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_section_title.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/space.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final size = context.eqR(40.0);
    final user = context.select((UserCubit cubit) => cubit.state.user);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.eqW(16.0),
        vertical: context.eqH(12.0),
      ),
      child: Row(
        children: [
          DashboardAvatar(image: Assets.images.avatarJason, size: size),
          HorizontalSpacing(context.eqW(12.0)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardSectionTitle(user == null ? 'Hi' : 'Hi, ${user.firstName}'),
                Text(
                  user == null ? '' : '@${user.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium.w500
                      .size(13.0)
                      .lh(18.0 / 13.0)
                      .c(AppColors.textPlaceholder),
                ),
              ],
            ),
          ),
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: Assets.images.bell.svg(semanticsLabel: 'Notifications'),
          ),
        ],
      ),
    );
  }
}
