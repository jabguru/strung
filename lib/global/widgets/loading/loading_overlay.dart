import 'package:strung/global/widgets/loading/loading_indicator.dart';
import 'package:strung/global/widgets/loading/loading_overlay_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Wraps the whole app (see app.dart) so any screen can trigger a full-screen
/// loading overlay via `context.showLoader()`/`context.hideLoader()` without
/// each screen managing its own overlay state.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Consumer<LoadingOverlayProvider>(
          builder: (context, provider, _) {
            if (!provider.isLoading) return const SizedBox.shrink();
            return ColoredBox(
              color: Colors.black.withValues(alpha: 0.3),
              child: const Center(child: LoadingIndicator(size: 36.0)),
            );
          },
        ),
      ],
    );
  }
}
