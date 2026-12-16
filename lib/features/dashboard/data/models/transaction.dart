import 'package:dart_mappable/dart_mappable.dart';
import 'package:strung/core/hooks/kobo_hook.dart';

part 'transaction.mapper.dart';

@MappableClass()
class TransactionModel with TransactionModelMappable {
  final String id;
  final String reference;

  /// In naira, without the fee.
  @MappableField(hook: KoboHook())
  final double amount;

  /// In naira.
  @MappableField(hook: KoboHook())
  final double fee;

  const TransactionModel({
    required this.id,
    required this.reference,
    required this.amount,
    this.fee = 0.0,
  });

  double get total => amount + fee;

  factory TransactionModel.fromMap(Map<String, dynamic> map) =>
      TransactionModelMapper.fromMap(map);
}
