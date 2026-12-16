// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'login_response.dart';

class LoginResponseModelMapper extends ClassMapperBase<LoginResponseModel> {
  LoginResponseModelMapper._();

  static LoginResponseModelMapper? _instance;
  static LoginResponseModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LoginResponseModelMapper._());
      UserModelMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LoginResponseModel';

  static String _$token(LoginResponseModel v) => v.token;
  static const Field<LoginResponseModel, String> _f$token = Field(
    'token',
    _$token,
  );
  static UserModel _$user(LoginResponseModel v) => v.user;
  static const Field<LoginResponseModel, UserModel> _f$user = Field(
    'user',
    _$user,
  );
  static String? _$refreshToken(LoginResponseModel v) => v.refreshToken;
  static const Field<LoginResponseModel, String> _f$refreshToken = Field(
    'refreshToken',
    _$refreshToken,
    opt: true,
  );

  @override
  final MappableFields<LoginResponseModel> fields = const {
    #token: _f$token,
    #user: _f$user,
    #refreshToken: _f$refreshToken,
  };

  static LoginResponseModel _instantiate(DecodingData data) {
    return LoginResponseModel(
      token: data.dec(_f$token),
      user: data.dec(_f$user),
      refreshToken: data.dec(_f$refreshToken),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LoginResponseModel fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LoginResponseModel>(map);
  }

  static LoginResponseModel fromJson(String json) {
    return ensureInitialized().decodeJson<LoginResponseModel>(json);
  }
}

mixin LoginResponseModelMappable {
  String toJson() {
    return LoginResponseModelMapper.ensureInitialized()
        .encodeJson<LoginResponseModel>(this as LoginResponseModel);
  }

  Map<String, dynamic> toMap() {
    return LoginResponseModelMapper.ensureInitialized()
        .encodeMap<LoginResponseModel>(this as LoginResponseModel);
  }

  LoginResponseModelCopyWith<
    LoginResponseModel,
    LoginResponseModel,
    LoginResponseModel
  >
  get copyWith =>
      _LoginResponseModelCopyWithImpl<LoginResponseModel, LoginResponseModel>(
        this as LoginResponseModel,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LoginResponseModelMapper.ensureInitialized().stringifyValue(
      this as LoginResponseModel,
    );
  }

  @override
  bool operator ==(Object other) {
    return LoginResponseModelMapper.ensureInitialized().equalsValue(
      this as LoginResponseModel,
      other,
    );
  }

  @override
  int get hashCode {
    return LoginResponseModelMapper.ensureInitialized().hashValue(
      this as LoginResponseModel,
    );
  }
}

extension LoginResponseModelValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LoginResponseModel, $Out> {
  LoginResponseModelCopyWith<$R, LoginResponseModel, $Out>
  get $asLoginResponseModel => $base.as(
    (v, t, t2) => _LoginResponseModelCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class LoginResponseModelCopyWith<
  $R,
  $In extends LoginResponseModel,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  UserModelCopyWith<$R, UserModel, UserModel> get user;
  $R call({String? token, UserModel? user, String? refreshToken});
  LoginResponseModelCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LoginResponseModelCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LoginResponseModel, $Out>
    implements LoginResponseModelCopyWith<$R, LoginResponseModel, $Out> {
  _LoginResponseModelCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LoginResponseModel> $mapper =
      LoginResponseModelMapper.ensureInitialized();
  @override
  UserModelCopyWith<$R, UserModel, UserModel> get user =>
      $value.user.copyWith.$chain((v) => call(user: v));
  @override
  $R call({String? token, UserModel? user, Object? refreshToken = $none}) =>
      $apply(
        FieldCopyWithData({
          if (token != null) #token: token,
          if (user != null) #user: user,
          if (refreshToken != $none) #refreshToken: refreshToken,
        }),
      );
  @override
  LoginResponseModel $make(CopyWithData data) => LoginResponseModel(
    token: data.get(#token, or: $value.token),
    user: data.get(#user, or: $value.user),
    refreshToken: data.get(#refreshToken, or: $value.refreshToken),
  );

  @override
  LoginResponseModelCopyWith<$R2, LoginResponseModel, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LoginResponseModelCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

