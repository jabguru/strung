import 'package:intl/intl.dart';

/// Formats [amount] like `₦1,500.50`.
String formatNaira(double amount) =>
    '₦${NumberFormat('#,##0.00', 'en').format(amount)}';
