import 'package:strung/global/widgets/loading/loading_overlay_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Kept as its own file rather than folded into context_extension.dart —
/// context_extension.dart is scoped to only the general-purpose
/// `ContextExtension` class; this one is specific to the loading overlay.
extension LoadingOverlayEx on BuildContext {
  bool get isLoading => read<LoadingOverlayProvider>().isLoading;

  void showLoader({bool shouldRebuild = true}) {
    read<LoadingOverlayProvider>().show(shouldRebuild: shouldRebuild);
  }

  void hideLoader({bool shouldRebuild = true}) {
    read<LoadingOverlayProvider>().hide(shouldRebuild: shouldRebuild);
  }
}
