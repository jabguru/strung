extension DoubleFormat on double {
  double percent(double percent) => this * percent / 100;

  String get intOrDouble {
    if (this == truncate()) {
      return toInt().toString();
    }
    return toStringAsFixed(2);
  }

  String get toShortMoney {
    if (this >= 1000000000) {
      return '${(this / 1000000000).toStringAsFixed(1)}B';
    } else if (this >= 1000000) {
      return '${(this / 1000000).toStringAsFixed(1)}M';
    } else if (this >= 1000) {
      return '${(this / 1000).toStringAsFixed(1)}K';
    } else {
      return toStringAsFixed(2);
    }
  }

  String get toShortMoneyInteger {
    if (this >= 1000000000) {
      return '${(this / 1000000000).toInt()}B';
    } else if (this >= 1000000) {
      return '${(this / 1000000).toInt()}M';
    } else if (this >= 1000) {
      return '${(this / 1000).toInt()}K';
    } else {
      return toInt().toString();
    }
  }
}
