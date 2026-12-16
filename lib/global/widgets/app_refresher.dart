import 'package:flutter/material.dart';

/// Thin wrapper over Flutter's built-in `RefreshIndicator` — the reference
/// app uses the `pull_to_refresh` package for a custom pull animation, but
/// that's an optional visual upgrade, not part of the architecture. Swap the
/// implementation here if you want that package later; call sites
/// (PaginatedListView, feature views) don't need to change.
class AppRefresher extends StatelessWidget {
  const AppRefresher({super.key, required this.child, this.onRefresh});

  final Widget child;

  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh?.call(),
      child: child,
    );
  }
}
