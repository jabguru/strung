import 'package:dart_mappable/dart_mappable.dart';

part 'balance_response.mapper.dart';

@MappableClass()
class BalanceResponseModel with BalanceResponseModelMappable {
  final double balance;

  const BalanceResponseModel({required this.balance});

  factory BalanceResponseModel.fromJson(String json) =>
      BalanceResponseModelMapper.fromJson(json);
  factory BalanceResponseModel.fromMap(Map<String, dynamic> map) =>
      BalanceResponseModelMapper.fromMap(map);
}
