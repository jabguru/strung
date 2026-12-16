// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'transaction.dart';

class TransactionModelMapper extends ClassMapperBase<TransactionModel> {
  TransactionModelMapper._();

  static TransactionModelMapper? _instance;
  static TransactionModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TransactionModelMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'TransactionModel';

  static String _$id(TransactionModel v) => v.id;
  static const Field<TransactionModel, String> _f$id = Field('id', _$id);
  static String _$reference(TransactionModel v) => v.reference;
  static const Field<TransactionModel, String> _f$reference = Field(
    'reference',
    _$reference,
  );
  static double _$amount(TransactionModel v) => v.amount;
  static const Field<TransactionModel, double> _f$amount = Field(
    'amount',
    _$amount,
    hook: KoboHook(),
  );
  static double _$fee(TransactionModel v) => v.fee;
  static const Field<TransactionModel, double> _f$fee = Field(
    'fee',
    _$fee,
    opt: true,
    def: 0.0,
    hook: KoboHook(),
  );

  @override
  final MappableFields<TransactionModel> fields = const {
    #id: _f$id,
    #reference: _f$reference,
    #amount: _f$amount,
    #fee: _f$fee,
  };

  static TransactionModel _instantiate(DecodingData data) {
    return TransactionModel(
      id: data.dec(_f$id),
      reference: data.dec(_f$reference),
      amount: data.dec(_f$amount),
      fee: data.dec(_f$fee),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TransactionModel fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TransactionModel>(map);
  }

  static TransactionModel fromJson(String json) {
    return ensureInitialized().decodeJson<TransactionModel>(json);
  }
}

mixin TransactionModelMappable {
  String toJson() {
    return TransactionModelMapper.ensureInitialized()
        .encodeJson<TransactionModel>(this as TransactionModel);
  }

  Map<String, dynamic> toMap() {
    return TransactionModelMapper.ensureInitialized()
        .encodeMap<TransactionModel>(this as TransactionModel);
  }

  TransactionModelCopyWith<TransactionModel, TransactionModel, TransactionModel>
  get copyWith =>
      _TransactionModelCopyWithImpl<TransactionModel, TransactionModel>(
        this as TransactionModel,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return TransactionModelMapper.ensureInitialized().stringifyValue(
      this as TransactionModel,
    );
  }

  @override
  bool operator ==(Object other) {
    return TransactionModelMapper.ensureInitialized().equalsValue(
      this as TransactionModel,
      other,
    );
  }

  @override
  int get hashCode {
    return TransactionModelMapper.ensureInitialized().hashValue(
      this as TransactionModel,
    );
  }
}

extension TransactionModelValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TransactionModel, $Out> {
  TransactionModelCopyWith<$R, TransactionModel, $Out>
  get $asTransactionModel =>
      $base.as((v, t, t2) => _TransactionModelCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TransactionModelCopyWith<$R, $In extends TransactionModel, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? reference, double? amount, double? fee});
  TransactionModelCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _TransactionModelCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TransactionModel, $Out>
    implements TransactionModelCopyWith<$R, TransactionModel, $Out> {
  _TransactionModelCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TransactionModel> $mapper =
      TransactionModelMapper.ensureInitialized();
  @override
  $R call({String? id, String? reference, double? amount, double? fee}) =>
      $apply(
        FieldCopyWithData({
          if (id != null) #id: id,
          if (reference != null) #reference: reference,
          if (amount != null) #amount: amount,
          if (fee != null) #fee: fee,
        }),
      );
  @override
  TransactionModel $make(CopyWithData data) => TransactionModel(
    id: data.get(#id, or: $value.id),
    reference: data.get(#reference, or: $value.reference),
    amount: data.get(#amount, or: $value.amount),
    fee: data.get(#fee, or: $value.fee),
  );

  @override
  TransactionModelCopyWith<$R2, TransactionModel, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TransactionModelCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

