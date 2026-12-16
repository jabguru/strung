import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:strung/features/dashboard/presentation/widgets/avatar_with_badge.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_section_title.dart';
import 'package:strung/features/dashboard/presentation/widgets/send_method_card.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/app_back_button.dart';
import 'package:strung/global/widgets/space.dart';

@RoutePage()
class SendMethodScreen extends StatelessWidget {
  const SendMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final images = Assets.images;
    final avatarSize = context.eqR(40.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.eqW(16.0),
                  vertical: context.eqH(6.0),
                ),
                child: const AppBackButton(
                  backgroundColor: AppColors.surfaceMuted,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    context.eqW(16.0),
                    context.eqH(24.0),
                    context.eqW(16.0),
                    context.eqH(24.0) + context.bottomPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose how you want to send',
                        style: context.textTheme.headlineLarge
                            ?.copyWith(letterSpacing: -0.8)
                            .w800
                            .lh(38.0 / 32.0)
                            .c(AppColors.textPrimary),
                      ),
                      VerticalSpacing(context.eqH(24.0)),
                      SendMethodCard(
                        image: images.sendWallet,
                        imageCenter: const Offset(24.5, 24.0),
                        title: 'To a Strung user',
                        subtitle: 'Send by username or email',
                      ),
                      VerticalSpacing(context.eqH(8.0)),
                      SendMethodCard(
                        image: images.sendBank,
                        imageCenter: const Offset(22.5, 24.0),
                        imageAngle: -9.0,
                        title: 'To a bank account',
                        subtitle: 'Send to any Nigerian bank',
                      ),
                      VerticalSpacing(context.eqH(40.0)),
                      const DashboardSectionTitle('Recent People'),
                      VerticalSpacing(context.eqH(16.0)),
                      _buildPerson(
                        context,
                        avatar: DashboardAvatar(
                          image: images.avatarJames,
                          size: avatarSize,
                        ),
                        name: 'Paul Mackenzie',
                        detail: '@maczie',
                      ),
                      VerticalSpacing(context.eqH(20.0)),
                      _buildPerson(
                        context,
                        avatar: const AvatarWithBadge.bank(),
                        name: 'Anita Frank',
                        detail: 'FirstBank • 3131******65',
                      ),
                      VerticalSpacing(context.eqH(20.0)),
                      _buildPerson(
                        context,
                        avatar: DashboardAvatar(
                          image: images.avatarTheresa,
                          size: avatarSize,
                        ),
                        name: 'Theresa Henry',
                        detail: '@pinky12',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPerson(
    BuildContext context, {
    required Widget avatar,
    required String name,
    required String detail,
  }) {
    final style = context.textTheme.bodyMedium;

    return MergeSemantics(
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
    );
  }
}
