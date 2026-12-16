import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/sample_recipients.dart';
import 'package:strung/features/dashboard/presentation/widgets/dashboard_avatar.dart';
import 'package:strung/features/dashboard/presentation/widgets/person_tile.dart';
import 'package:strung/features/dashboard/presentation/widgets/summary_row.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/app_text_field.dart';
import 'package:strung/global/widgets/space.dart';

/// Asks whether [recipient] is the right person, then whether the transfer is
/// right. Returns true once both are confirmed.
Future<bool> showConfirmTransferSheet(
  BuildContext context, {
  required Recipient recipient,
}) async {
  final isConfirmed = await Navigator.of(context).push(
    _BlurredSheetRoute<bool>(
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0.0,
      modalBarrierColor: AppColors.scrim,
      barrierLabel: MaterialLocalizations.of(context).scrimLabel,
      builder: (_) => _ConfirmTransferSheet(recipient: recipient),
    ),
  );
  return isConfirmed ?? false;
}

/// Blurs what is behind the sheet, more as the sheet opens.
class _BlurredSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _BlurredSheetRoute({
    required super.builder,
    required super.isScrollControlled,
    super.useSafeArea,
    super.backgroundColor,
    super.elevation,
    super.modalBarrierColor,
    super.barrierLabel,
  });

  static const _blur = 3.4;

  @override
  Widget buildModalBarrier() {
    return AnimatedBuilder(
      animation: animation!,
      builder: (context, child) {
        final sigma = _blur * animation!.value;
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: child,
        );
      },
      child: super.buildModalBarrier(),
    );
  }
}

class _ConfirmTransferSheet extends StatefulWidget {
  const _ConfirmTransferSheet({required this.recipient});

  final Recipient recipient;

  @override
  State<_ConfirmTransferSheet> createState() => _ConfirmTransferSheetState();
}

class _ConfirmTransferSheetState extends State<_ConfirmTransferSheet> {
  final _descriptionController = TextEditingController();
  var _isRecipientConfirmed = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _showStep({required bool isRecipientConfirmed}) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isRecipientConfirmed = isRecipientConfirmed);
  }

  @override
  Widget build(BuildContext context) {
    final inset = context.eqR(6.0);
    final topRadius = Radius.circular(context.eqR(34.0));
    final bottomRadius = Radius.circular(context.eqR(56.0));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        inset,
        0.0,
        inset,
        inset + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Material(
        color: AppColors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.only(
          topLeft: topRadius,
          topRight: topRadius,
          bottomLeft: bottomRadius,
          bottomRight: bottomRadius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildGrabber(context),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.eqW(16.0),
                  context.eqH(16.0),
                  context.eqW(16.0),
                  context.eqH(20.0),
                ),
                child: Column(
                  children: [
                    _buildSteps(context),
                    VerticalSpacing(context.eqH(20.0)),
                    _buildButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrabber(BuildContext context) {
    return Container(
      height: context.eqH(16.0),
      padding: EdgeInsets.only(top: context.eqH(5.0)),
      alignment: Alignment.topCenter,
      child: Container(
        width: context.eqW(58.0),
        height: 4.0,
        decoration: const ShapeDecoration(
          color: AppColors.grabber,
          shape: StadiumBorder(),
        ),
      ),
    );
  }

  /// Fades one step out and the next in, while the sheet eases to its new
  /// height. The buttons are in the same place in both, so they stay put.
  Widget _buildSteps(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);

    return AnimatedSize(
      duration: duration,
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        // One after the other, so that they don't show through each other.
        switchInCurve: const Interval(0.4, 1.0),
        switchOutCurve: const Interval(0.6, 1.0),
        // The outgoing step is left out of the size, so that the sheet starts
        // resizing right away instead of after the fade.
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
        child: KeyedSubtree(
          // The fade needs a key on each step to tell them apart.
          key: ValueKey(_isRecipientConfirmed),
          child: _isRecipientConfirmed
              ? _buildTransferStep(context)
              : _buildRecipientStep(context),
        ),
      ),
    );
  }

  Widget _buildRecipientStep(BuildContext context) {
    final recipient = widget.recipient;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeading(
          context,
          title: 'Confirm recipient',
          subtitle: const TextSpan(text: 'Is this the right person?'),
        ),
        VerticalSpacing(context.eqH(32.0)),
        Center(
          child: DashboardAvatar(
            image: recipient.image,
            size: context.eqR(100.0),
            showBadge: false,
          ),
        ),
        VerticalSpacing(context.eqH(8.0)),
        Text(
          recipient.name,
          textAlign: TextAlign.center,
          style: context.textTheme.titleLarge
              ?.copyWith(letterSpacing: -0.2)
              .w700
              .size(20.0)
              .lh(28.0 / 20.0)
              .c(AppColors.textPrimary),
        ),
        Text(
          '@${recipient.username}',
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium.w500
              .size(14.0)
              .lh(20.0 / 14.0)
              .c(AppColors.textPlaceholder),
        ),
      ],
    );
  }

  Widget _buildTransferStep(BuildContext context) {
    final recipient = widget.recipient;
    final amount = context.watch<SendAmountCubit>().state.formatted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeading(
          context,
          title: 'Confirm transfer',
          subtitle: TextSpan(
            children: [
              const TextSpan(text: "You're sending "),
              TextSpan(
                text: amount,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              TextSpan(text: ' to ${recipient.name}'),
            ],
          ),
        ),
        VerticalSpacing(context.eqH(32.0)),
        Container(
          padding: EdgeInsets.all(context.eqR(12.0)),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(context.eqR(20.0)),
          ),
          child: Column(
            spacing: context.eqH(12.0),
            children: [
              Container(
                padding: EdgeInsets.all(context.eqR(8.0)),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(context.eqR(16.0)),
                ),
                child: PersonTile(
                  avatar: DashboardAvatar(
                    image: recipient.image,
                    size: context.eqR(40.0),
                  ),
                  name: recipient.name,
                  detail: '@${recipient.username}',
                ),
              ),
              SummaryRow(label: 'Amount', value: amount),
              const SummaryRow(label: 'Fee', value: '₦0.00'),
              SummaryRow(label: 'Total', value: amount),
            ],
          ),
        ),
        VerticalSpacing(context.eqH(16.0)),
        AppTextField(
          label: 'Description',
          labelNote: '(Optional)',
          placeholder: "What's this transfer for?",
          controller: _descriptionController,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }

  Widget _buildHeading(
    BuildContext context, {
    required String title,
    required TextSpan subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.textTheme.headlineMedium
              ?.copyWith(letterSpacing: -0.6)
              .w700
              .size(28.0)
              .lh(36.0 / 28.0)
              .c(AppColors.textPrimary),
        ),
        VerticalSpacing(context.eqH(4.0)),
        Text.rich(
          subtitle,
          style: context.textTheme.bodyMedium
              .size(14.0)
              .lh(20.0 / 14.0)
              .c(AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      spacing: context.eqH(8.0),
      children: [
        AppButton.primary(
          text: _isRecipientConfirmed ? 'Confirm and send' : 'Yes, continue',
          onTap: () => _isRecipientConfirmed
              ? Navigator.of(context).pop(true)
              : _showStep(isRecipientConfirmed: true),
        ),
        AppButton.secondary(
          text: _isRecipientConfirmed ? 'Go back' : 'Choose someone else',
          backgroundColor: AppColors.surfaceMuted,
          foregroundColor: AppColors.textSecondary,
          onTap: () => _isRecipientConfirmed
              ? _showStep(isRecipientConfirmed: false)
              : Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
