import 'package:flutter/material.dart';

/// Small sized spinner used by PaginatedListView and the loading overlay.
/// Swap for a branded animation once you have one.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key, this.size = 24.0});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(strokeWidth: 2.5),
    );
  }
}
