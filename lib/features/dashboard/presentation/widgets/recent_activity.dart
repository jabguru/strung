import 'package:flutter/material.dart';
import 'package:strung/features/dashboard/presentation/widgets/avatar_with_badge.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_section_title.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/space.dart';

class RecentActivity extends StatelessWidget {
  const RecentActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final size = context.eqR(40.0);

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: DashboardSectionTitle('Recent Activity')),
            Text(
              'See all',
              style: context.textTheme.bodyMedium.w500
                  .size(14.0)
                  .c(AppColors.primary),
            ),
          ],
        ),
        VerticalSpacing(context.eqH(12.0)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.eqW(16.0),
            vertical: context.eqH(16.0),
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(context.eqR(20.0)),
          ),
          child: Column(
            spacing: context.eqH(24.0),
            children: [
              _buildRow(
                context,
                leading: AvatarWithBadge(
                  badgeTop: 30.0,
                  badge: _buildAtBadge(context),
                  child: DashboardAvatar(
                    image: Assets.images.avatarAnita,
                    size: size,
                    showBadge: false,
                  ),
                ),
                title: 'To Anita',
                subtitle: 'Transfer • Yesterday',
                amount: '-₦5,000',
              ),
              _buildRow(
                context,
                leading: Assets.images.spotify.svg(
                  width: size,
                  height: size,
                  excludeFromSemantics: true,
                ),
                title: 'Spotify',
                subtitle: 'Subscription • Nov 10',
                amount: '-₦1,600',
              ),
              _buildRow(
                context,
                leading: const AvatarWithBadge.bank(badgeTop: 30.0),
                title: 'Anita Frank',
                subtitle: 'Transfer • Nov 1',
                amount: '-₦100,000',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required Widget leading,
    required String title,
    required String subtitle,
    required String amount,
  }) {
    final style = context.textTheme.bodyMedium;

    return MergeSemantics(
      child: Row(
        children: [
          leading,
          HorizontalSpacing(context.eqW(12.0)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: style.w600
                      .size(16.0)
                      .lh(24.0 / 16.0)
                      .c(AppColors.textPrimary),
                ),
                VerticalSpacing(context.eqH(2.0)),
                Text(
                  subtitle,
                  style: style
                      .size(13.0)
                      .lh(18.0 / 13.0)
                      .c(AppColors.textPlaceholder),
                ),
              ],
            ),
          ),
          HorizontalSpacing(context.eqW(12.0)),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.eqW(130.0)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount,
                style: style.w600
                    .fontFamily(FontFamily.sora)
                    .size(14.0)
                    .c(AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAtBadge(BuildContext context) {
    return ExcludeSemantics(
      child: OverflowBox(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: Text(
          '@',
          textScaler: TextScaler.noScaling,
          style: context.textTheme.bodyMedium
              .size(context.eqR(14.0))
              .lh(1.0)
              .c(AppColors.primary),
        ),
      ),
    );
  }
}
