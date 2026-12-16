import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/presentation/cubit/recipient_search_cubit.dart';
import 'package:strung/features/dashboard/presentation/sample_recipients.dart';
import 'package:strung/features/dashboard/presentation/widgets/confirm_transfer_sheet.dart';
import 'package:strung/features/dashboard/presentation/widgets/contact_item.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_section_title.dart';
import 'package:strung/features/dashboard/presentation/widgets/person_tile.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/app_back_button.dart';
import 'package:strung/global/widgets/app_text_field.dart';
import 'package:strung/global/widgets/space.dart';

@RoutePage()
class SendRecipientScreen extends StatefulWidget {
  const SendRecipientScreen({super.key});

  @override
  State<SendRecipientScreen> createState() => _SendRecipientScreenState();
}

class _SendRecipientScreenState extends State<SendRecipientScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _select(Recipient recipient) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final isConfirmed = await showConfirmTransferSheet(
      context,
      recipient: recipient,
    );
    if (!isConfirmed || !mounted) return;
    context.router.push(SendPinRoute(recipient: recipient));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Lives with the screen, so each visit starts with an empty search.
      create: (_) => RecipientSearchCubit(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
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
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(
                      top: context.eqH(24.0),
                      bottom: context.eqH(24.0) + context.bottomPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSearch(context),
                        VerticalSpacing(context.eqH(40.0)),
                        BlocBuilder<RecipientSearchCubit, RecipientSearchState>(
                          builder: (context, state) => _buildFading(
                            context,
                            // Keyed on this alone, so that the results don't
                            // fade again with every letter.
                            key: ValueKey(state.isSearching),
                            child: state.isSearching
                                ? _buildResults(context, state.results)
                                : _buildSuggestions(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Fades one list out and then the other in.
  Widget _buildFading(
    BuildContext context, {
    required Key key,
    required Widget child,
  }) {
    return AnimatedSwitcher(
      duration: context.motion(200),
      switchInCurve: const Interval(0.5, 1.0),
      switchOutCurve: const Interval(0.5, 1.0),
      layoutBuilder: (current, previous) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final child in previous)
            Positioned(
              key: child.key,
              top: 0.0,
              left: 0.0,
              right: 0.0,
              child: IgnorePointer(child: ExcludeSemantics(child: child)),
            ),
          ?current,
        ],
      ),
      child: KeyedSubtree(key: key, child: child),
    );
  }

  Widget _buildSearch(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Who are you sending to?',
            style: context.textTheme.headlineLarge
                ?.copyWith(letterSpacing: -0.8)
                .w800
                .lh(38.0 / 32.0)
                .c(AppColors.textPrimary),
          ),
          VerticalSpacing(context.eqH(24.0)),
          Builder(
            builder: (context) => AppTextField(
              label: 'Strung username',
              showLabel: false,
              placeholder: 'Enter Strung username',
              icon: Assets.images.atSymbol,
              controller: _searchController,
              onChanged: context.read<RecipientSearchCubit>().search,
              textInputAction: TextInputAction.search,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(BuildContext context) {
    final padding = EdgeInsets.symmetric(horizontal: context.eqW(16.0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding,
          child: const DashboardSectionTitle('Saved Recipients'),
        ),
        VerticalSpacing(context.eqH(12.0)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: context.eqW(12.0),
            children: [
              for (final recipient in SampleRecipients.saved)
                ContactItem(
                  name: recipient.name,
                  onTap: () => _select(recipient),
                  child: DashboardAvatar(
                    image: recipient.image,
                    size: context.eqR(60.0),
                    showBadge: recipient.hasBadge,
                  ),
                ),
            ],
          ),
        ),
        VerticalSpacing(context.eqH(32.0)),
        Padding(
          padding: padding,
          child: const DashboardSectionTitle('Recent Recipients'),
        ),
        VerticalSpacing(context.eqH(16.0)),
        _buildPeople(context, SampleRecipients.recent),
      ],
    );
  }

  Widget _buildResults(BuildContext context, List<Recipient> results) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
          child: Semantics(
            liveRegion: true,
            child: Text(
              results.isEmpty ? 'No one found' : 'Search results',
              style: context.textTheme.bodyMedium.w600
                  .size(14.0)
                  .lh(20.0 / 14.0)
                  .c(AppColors.textTertiary),
            ),
          ),
        ),
        VerticalSpacing(context.eqH(16.0)),
        _buildPeople(context, results),
      ],
    );
  }

  Widget _buildPeople(BuildContext context, List<Recipient> people) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
      child: Column(
        spacing: context.eqH(20.0),
        children: [
          for (final recipient in people)
            PersonTile(
              avatar: DashboardAvatar(
                image: recipient.image,
                size: context.eqR(40.0),
              ),
              name: recipient.name,
              detail: '@${recipient.username}',
              onTap: () => _select(recipient),
            ),
        ],
      ),
    );
  }
}
