// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'recipient.dart';

class RecipientModelMapper extends ClassMapperBase<RecipientModel> {
  RecipientModelMapper._();

  static RecipientModelMapper? _instance;
  static RecipientModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RecipientModelMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'RecipientModel';

  static String _$id(RecipientModel v) => v.id;
  static const Field<RecipientModel, String> _f$id = Field('id', _$id);
  static String _$firstName(RecipientModel v) => v.firstName;
  static const Field<RecipientModel, String> _f$firstName = Field(
    'firstName',
    _$firstName,
  );
  static String _$username(RecipientModel v) => v.username;
  static const Field<RecipientModel, String> _f$username = Field(
    'username',
    _$username,
  );
  static String? _$lastName(RecipientModel v) => v.lastName;
  static const Field<RecipientModel, String> _f$lastName = Field(
    'lastName',
    _$lastName,
    opt: true,
  );
  static String? _$photo(RecipientModel v) => v.photo;
  static const Field<RecipientModel, String> _f$photo = Field(
    'photo',
    _$photo,
    opt: true,
  );

  @override
  final MappableFields<RecipientModel> fields = const {
    #id: _f$id,
    #firstName: _f$firstName,
    #username: _f$username,
    #lastName: _f$lastName,
    #photo: _f$photo,
  };

  static RecipientModel _instantiate(DecodingData data) {
    return RecipientModel(
      id: data.dec(_f$id),
      firstName: data.dec(_f$firstName),
      username: data.dec(_f$username),
      lastName: data.dec(_f$lastName),
      photo: data.dec(_f$photo),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RecipientModel fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RecipientModel>(map);
  }

  static RecipientModel fromJson(String json) {
    return ensureInitialized().decodeJson<RecipientModel>(json);
  }
}

mixin RecipientModelMappable {
  String toJson() {
    return RecipientModelMapper.ensureInitialized().encodeJson<RecipientModel>(
      this as RecipientModel,
    );
  }

  Map<String, dynamic> toMap() {
    return RecipientModelMapper.ensureInitialized().encodeMap<RecipientModel>(
      this as RecipientModel,
    );
  }

  RecipientModelCopyWith<RecipientModel, RecipientModel, RecipientModel>
  get copyWith => _RecipientModelCopyWithImpl<RecipientModel, RecipientModel>(
    this as RecipientModel,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return RecipientModelMapper.ensureInitialized().stringifyValue(
      this as RecipientModel,
    );
  }

  @override
  bool operator ==(Object other) {
    return RecipientModelMapper.ensureInitialized().equalsValue(
      this as RecipientModel,
      other,
    );
  }

  @override
  int get hashCode {
    return RecipientModelMapper.ensureInitialized().hashValue(
      this as RecipientModel,
    );
  }
}

extension RecipientModelValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RecipientModel, $Out> {
  RecipientModelCopyWith<$R, RecipientModel, $Out> get $asRecipientModel =>
      $base.as((v, t, t2) => _RecipientModelCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class RecipientModelCopyWith<$R, $In extends RecipientModel, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? firstName,
    String? username,
    String? lastName,
    String? photo,
  });
  RecipientModelCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _RecipientModelCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RecipientModel, $Out>
    implements RecipientModelCopyWith<$R, RecipientModel, $Out> {
  _RecipientModelCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RecipientModel> $mapper =
      RecipientModelMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? firstName,
    String? username,
    Object? lastName = $none,
    Object? photo = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (firstName != null) #firstName: firstName,
      if (username != null) #username: username,
      if (lastName != $none) #lastName: lastName,
      if (photo != $none) #photo: photo,
    }),
  );
  @override
  RecipientModel $make(CopyWithData data) => RecipientModel(
    id: data.get(#id, or: $value.id),
    firstName: data.get(#firstName, or: $value.firstName),
    username: data.get(#username, or: $value.username),
    lastName: data.get(#lastName, or: $value.lastName),
    photo: data.get(#photo, or: $value.photo),
  );

  @override
  RecipientModelCopyWith<$R2, RecipientModel, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RecipientModelCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

