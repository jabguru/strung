import 'package:flutter/material.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:toastification/toastification.dart';

enum ToastType { success, error, info, warning }

Color _colorFor(ToastType type) {
  return switch (type) {
    ToastType.success => AppColors.success,
    ToastType.error => AppColors.danger,
    ToastType.info => AppColors.primary,
    ToastType.warning => Colors.orange,
  };
}

IconData _iconFor(ToastType type) {
  return switch (type) {
    ToastType.success => Icons.check_circle,
    ToastType.error => Icons.error,
    ToastType.info => Icons.info,
    ToastType.warning => Icons.warning,
  };
}

/// `showAppToast(context, type: ToastType.success, title: "...", description: "...")`
void showAppToast(
  BuildContext context, {
  required ToastType type,
  required String title,
  String? description,
  Duration duration = const Duration(seconds: 4),
}) {
  toastification.show(
    context: context,
    type: switch (type) {
      ToastType.success => ToastificationType.success,
      ToastType.error => ToastificationType.error,
      ToastType.info => ToastificationType.info,
      ToastType.warning => ToastificationType.warning,
    },
    // The simple style leaves the description out.
    style: description == null
        ? ToastificationStyle.simple
        : ToastificationStyle.flat,
    autoCloseDuration: duration,
    alignment: Alignment.topCenter,
    icon: Icon(_iconFor(type), color: _colorFor(type)),
    title: Text(title),
    description: description != null ? Text(description) : null,
  );
}
