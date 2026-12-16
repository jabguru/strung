import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/recipient_search_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/suggested_recipients_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/confirm_transfer_sheet.dart';
import 'package:strung/features/dashboard/presentation/widgets/contact_item.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_section_title.dart';
import 'package:strung/features/dashboard/presentation/widgets/people_placeholder.dart';
import 'package:strung/features/dashboard/presentation/widgets/person_tile.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/app_back_button.dart';
import 'package:strung/global/widgets/app_text_field.dart';
import 'package:strung/global/widgets/pressable.dart';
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

  Future<void> _select(RecipientModel recipient) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final description = await showConfirmTransferSheet(
      context,
      recipient: recipient,
    );
    if (description == null || !mounted) return;
    context.router.push(
      SendPinRoute(recipient: recipient, description: description),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<DashboardRepository>();
    final userId = context.read<UserCubit>().state.user?.id;

    return MultiBlocProvider(
      // These live with the screen, so each visit starts with an empty search.
      providers: [
        BlocProvider(
          create: (_) =>
              RecipientSearchCubit(repository: repository, userId: userId),
        ),
        BlocProvider(
          create: (_) =>
              SuggestedRecipientsCubit(repository: repository, userId: userId)
                ..load(),
        ),
      ],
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
                                ? _buildResults(context, state)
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
    return BlocBuilder<SuggestedRecipientsCubit, SuggestedRecipientsState>(
      builder: (context, state) => _buildFading(
        context,
        key: ValueKey(state.runtimeType),
        child: switch (state) {
          SuggestedRecipientsLoading() => _buildSuggestedPeople(context),
          SuggestedRecipientsSuccess(:final saved, :final recent) =>
            _buildSuggestedPeople(context, saved: saved, recent: recent),
          SuggestedRecipientsError() => _buildError(
            context,
            onRetry: context.read<SuggestedRecipientsCubit>().load,
          ),
        },
      ),
    );
  }

  /// Grey shapes take the place of either list while it is null.
  Widget _buildSuggestedPeople(
    BuildContext context, {
    List<RecipientModel>? saved,
    List<RecipientModel>? recent,
  }) {
    final padding = EdgeInsets.symmetric(horizontal: context.eqW(16.0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (saved == null || saved.isNotEmpty) ...[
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
                if (saved == null)
                  for (var i = 0; i < SuggestedRecipientsCubit.savedCount; i++)
                    ContactItem(
                      name: '',
                      child: PlaceholderShape(
                        width: context.eqR(60.0),
                        height: context.eqR(60.0),
                      ),
                    )
                else
                  for (final recipient in saved)
                    ContactItem(
                      name: recipient.firstName,
                      onTap: () => _select(recipient),
                      child: DashboardAvatar.network(
                        photoUrl: recipient.photo,
                        size: context.eqR(60.0),
                      ),
                    ),
              ],
            ),
          ),
          VerticalSpacing(context.eqH(32.0)),
        ],
        if (recent == null || recent.isNotEmpty) ...[
          Padding(
            padding: padding,
            child: const DashboardSectionTitle('Recent Recipients'),
          ),
          VerticalSpacing(context.eqH(16.0)),
          _buildPeople(context, recent),
        ],
      ],
    );
  }

  Widget _buildResults(BuildContext context, RecipientSearchState state) {
    if (state.status == RecipientSearchStatus.error) {
      return _buildError(
        context,
        onRetry: context.read<RecipientSearchCubit>().retry,
      );
    }
    final isLoading = state.status == RecipientSearchStatus.loading;
    final results = state.results;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
          child: Semantics(
            liveRegion: true,
            child: Text(
              isLoading
                  ? 'Searching…'
                  : results.isEmpty
                  ? 'No one found'
                  : 'Search results',
              style: context.textTheme.bodyMedium.w600
                  .size(14.0)
                  .lh(20.0 / 14.0)
                  .c(AppColors.textTertiary),
            ),
          ),
        ),
        VerticalSpacing(context.eqH(16.0)),
        _buildPeople(context, isLoading && results.isEmpty ? null : results),
      ],
    );
  }

  Widget _buildError(BuildContext context, {required VoidCallback onRetry}) {
    final style = context.textTheme.bodyMedium.size(14.0).lh(20.0 / 14.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              "We couldn't load people. Check your internet and try again.",
              style: style.c(AppColors.textTertiary),
            ),
          ),
          Semantics(
            button: true,
            child: Pressable(
              onTap: onRetry,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: context.eqH(12.0)),
                child: Text(
                  'Try again',
                  style: style.w600.c(AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Grey shapes take the place of [people] while it is null.
  Widget _buildPeople(BuildContext context, List<RecipientModel>? people) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
      child: people == null
          ? const PeoplePlaceholder()
          : Column(
              spacing: context.eqH(20.0),
              children: [
                for (final recipient in people)
                  PersonTile(
                    key: ValueKey(recipient.id),
                    avatar: DashboardAvatar.network(
                      photoUrl: recipient.photo,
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
