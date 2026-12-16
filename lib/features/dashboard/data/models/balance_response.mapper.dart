// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'balance_response.dart';

class BalanceResponseModelMapper extends ClassMapperBase<BalanceResponseModel> {
  BalanceResponseModelMapper._();

  static BalanceResponseModelMapper? _instance;
  static BalanceResponseModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BalanceResponseModelMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'BalanceResponseModel';

  static double _$balance(BalanceResponseModel v) => v.balance;
  static const Field<BalanceResponseModel, double> _f$balance = Field(
    'balance',
    _$balance,
  );

  @override
  final MappableFields<BalanceResponseModel> fields = const {
    #balance: _f$balance,
  };

  static BalanceResponseModel _instantiate(DecodingData data) {
    return BalanceResponseModel(balance: data.dec(_f$balance));
  }

  @override
  final Function instantiate = _instantiate;

  static BalanceResponseModel fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BalanceResponseModel>(map);
  }

  static BalanceResponseModel fromJson(String json) {
    return ensureInitialized().decodeJson<BalanceResponseModel>(json);
  }
}

mixin BalanceResponseModelMappable {
  String toJson() {
    return BalanceResponseModelMapper.ensureInitialized()
        .encodeJson<BalanceResponseModel>(this as BalanceResponseModel);
  }

  Map<String, dynamic> toMap() {
    return BalanceResponseModelMapper.ensureInitialized()
        .encodeMap<BalanceResponseModel>(this as BalanceResponseModel);
  }

  BalanceResponseModelCopyWith<
    BalanceResponseModel,
    BalanceResponseModel,
    BalanceResponseModel
  >
  get copyWith =>
      _BalanceResponseModelCopyWithImpl<
        BalanceResponseModel,
        BalanceResponseModel
      >(this as BalanceResponseModel, $identity, $identity);
  @override
  String toString() {
    return BalanceResponseModelMapper.ensureInitialized().stringifyValue(
      this as BalanceResponseModel,
    );
  }

  @override
  bool operator ==(Object other) {
    return BalanceResponseModelMapper.ensureInitialized().equalsValue(
      this as BalanceResponseModel,
      other,
    );
  }

  @override
  int get hashCode {
    return BalanceResponseModelMapper.ensureInitialized().hashValue(
      this as BalanceResponseModel,
    );
  }
}

extension BalanceResponseModelValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BalanceResponseModel, $Out> {
  BalanceResponseModelCopyWith<$R, BalanceResponseModel, $Out>
  get $asBalanceResponseModel => $base.as(
    (v, t, t2) => _BalanceResponseModelCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class BalanceResponseModelCopyWith<
  $R,
  $In extends BalanceResponseModel,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({double? balance});
  BalanceResponseModelCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _BalanceResponseModelCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BalanceResponseModel, $Out>
    implements BalanceResponseModelCopyWith<$R, BalanceResponseModel, $Out> {
  _BalanceResponseModelCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BalanceResponseModel> $mapper =
      BalanceResponseModelMapper.ensureInitialized();
  @override
  $R call({double? balance}) =>
      $apply(FieldCopyWithData({if (balance != null) #balance: balance}));
  @override
  BalanceResponseModel $make(CopyWithData data) =>
      BalanceResponseModel(balance: data.get(#balance, or: $value.balance));

  @override
  BalanceResponseModelCopyWith<$R2, BalanceResponseModel, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _BalanceResponseModelCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

