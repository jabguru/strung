import 'package:flutter/material.dart';

class LoadingOverlayProvider extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// [shouldRebuild] can be set to false if `setState(() {})` is already called.
  void show({bool shouldRebuild = true}) {
    _isLoading = true;
    if (shouldRebuild) {
      try {
        assert(ChangeNotifier.debugAssertNotDisposed(this));
        notifyListeners();
      } catch (_) {}
    }
  }

  /// [shouldRebuild] can be set to false if `setState(() {})` is already called.
  void hide({bool shouldRebuild = true}) {
    _isLoading = false;
    if (shouldRebuild) {
      try {
        assert(ChangeNotifier.debugAssertNotDisposed(this));
        notifyListeners();
      } catch (_) {}
    }
  }
}
