import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/util/extensions/text_style_extension.dart';
import 'package:strung/global/widgets/space.dart';

/// Labelled text input matching the Figma "Input / Text Field" component.
/// Works inside a [Form]: errors from [validator] show under the field.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.showLabel = true,
    this.labelNote,
    this.placeholder,
    this.icon,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;

  /// When false, only screen readers get the label.
  final bool showLabel;

  /// Shown after the label, such as "(Optional)".
  final String? labelNote;
  final String? placeholder;
  final SvgGenImage? icon;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  /// For passwords. Also turns off suggestions and autocorrect.
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  /// Typing stops having an effect at this many characters.
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final textStyle = context.textTheme.bodyMedium.w500;

    return FormField<String>(
      validator: (_) => validator?.call(controller.text),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showLabel) ...[
            // The input carries the label for screen readers.
            ExcludeSemantics(child: _buildLabel(context)),
            VerticalSpacing(context.eqH(8.0)),
          ],
          Semantics(
            label: labelNote == null ? label : '$label $labelNote',
            child: TextField(
              controller: controller,
              onChanged: (value) {
                field.didChange(value);
                onChanged?.call(value);
              },
              onSubmitted: (_) => onSubmitted?.call(),
              obscureText: obscureText,
              autocorrect: false,
              enableSuggestions: !obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              autofillHints: autofillHints,
              inputFormatters: [
                if (maxLength != null)
                  LengthLimitingTextInputFormatter(maxLength),
              ],
              style: textStyle.c(AppColors.textPrimary),
              cursorColor: AppColors.primary,
              cursorWidth: 1.0,
              cursorHeight: 16.0,
              decoration: _buildDecoration(
                context,
                hintStyle: textStyle.c(AppColors.textPlaceholder),
                hasError: field.hasError,
              ),
            ),
          ),
          if (field.errorText case final errorText?) ...[
            VerticalSpacing(context.eqH(8.0)),
            _buildError(context, errorText),
          ],
        ],
      ),
    );
  }

  Widget _buildLabel(BuildContext context) {
    final style = context.textTheme.bodyMedium;

    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (labelNote != null)
            TextSpan(
              text: ' $labelNote',
              style: style.size(13.0).c(AppColors.textPlaceholder),
            ),
        ],
      ),
      style: style.w500.c(AppColors.textTertiary),
    );
  }

  InputDecoration _buildDecoration(
    BuildContext context, {
    required TextStyle? hintStyle,
    required bool hasError,
  }) {
    OutlineInputBorder border(Color? color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.eqR(20.0)),
      borderSide: color == null
          ? BorderSide.none
          : BorderSide(color: color, width: 1.5),
    );

    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: WidgetStateColor.resolveWith(
        (states) => hasError || states.contains(WidgetState.focused)
            ? AppColors.white
            : AppColors.surfaceMuted,
      ),
      hoverColor: Colors.transparent,
      hintText: placeholder,
      hintStyle: hintStyle,
      contentPadding: EdgeInsets.fromLTRB(
        context.eqW(16.0),
        context.eqH(14.0),
        context.eqW(16.0),
        context.eqH(14.0),
      ),
      prefixIconConstraints: const BoxConstraints(),
      prefixIcon: icon == null
          ? null
          : Padding(
              padding: EdgeInsets.only(
                left: context.eqW(14.0),
                // Flutter adds another 4px before the text.
                right: context.eqW(10.0) - 4.0,
              ),
              child: SizedBox.square(
                dimension: context.eqR(20.0),
                child: Center(child: icon!.svg(excludeFromSemantics: true)),
              ),
            ),
      enabledBorder: border(hasError ? AppColors.danger : null),
      focusedBorder: border(hasError ? AppColors.danger : AppColors.primary),
    );
  }

  Widget _buildError(BuildContext context, String errorText) {
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          SizedBox.square(
            dimension: context.eqR(16.0),
            child: Center(
              child: Assets.images.infoError.svg(excludeFromSemantics: true),
            ),
          ),
          HorizontalSpacing(context.eqW(4.0)),
          Expanded(
            child: Text(
              errorText,
              style: context.textTheme.bodySmall
                  ?.copyWith(letterSpacing: 0.2)
                  .lh(16.0 / 12.0)
                  .c(AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
