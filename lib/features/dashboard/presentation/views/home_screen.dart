import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_nav_bar.dart';
import 'package:strung/features/dashboard/presentation/widgets/promo_banner.dart';
import 'package:strung/features/dashboard/presentation/widgets/quick_send.dart';
import 'package:strung/features/dashboard/presentation/widgets/recent_activity.dart';
import 'package:strung/features/dashboard/presentation/widgets/spending_trend.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/widgets/space.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// How far the page itself moves before it refreshes. iOS slows the pull, so
  /// the finger travels further than this.
  static const _refreshPullDistance = 80.0;

  @override
  void initState() {
    super.initState();
    // Logging in already brought the balance; this only makes sure of it.
    context.read<UserCubit>().refreshQuietly();
  }

  @override
  Widget build(BuildContext context) {
    final sidePadding = EdgeInsets.symmetric(horizontal: context.eqW(16.0));
    final navBottom = context.eqH(25.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.surfaceMuted,
        body: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const DashboardHeader(),
                  Expanded(
                    child: CustomScrollView(
                      // The refresh control needs the page to bounce.
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        CupertinoSliverRefreshControl(
                          refreshTriggerPullDistance: _refreshPullDistance,
                          onRefresh: context.read<UserCubit>().getUser,
                        ),
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              VerticalSpacing(context.eqH(8.0)),
                              Padding(
                                padding: sidePadding,
                                child: const BalanceCard(),
                              ),
                              VerticalSpacing(context.eqH(32.0)),
                              const QuickSend(),
                              VerticalSpacing(context.eqH(32.0)),
                              Padding(
                                padding: sidePadding,
                                child: const PromoBanner(),
                              ),
                              VerticalSpacing(context.eqH(32.0)),
                              Padding(
                                padding: sidePadding,
                                child: const RecentActivity(),
                              ),
                              VerticalSpacing(context.eqH(32.0)),
                              Padding(
                                padding: sidePadding,
                                child: const SpendingTrend(),
                              ),
                              // Clears the nav bar, which floats over the page.
                              VerticalSpacing(
                                navBottom +
                                    context.eqR(68.0) +
                                    context.eqH(18.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(bottom: navBottom, child: const DashboardNavBar()),
          ],
        ),
      ),
    );
  }
}
