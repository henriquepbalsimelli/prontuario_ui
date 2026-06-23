// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_token_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AuthTokenResponse extends AuthTokenResponse {
  @override
  final String doctorId;
  @override
  final BuiltMap<String, JsonObject?>? preferences;
  @override
  final String accessToken;
  @override
  final String tokenType;
  @override
  final int expiresIn;

  factory _$AuthTokenResponse(
          [void Function(AuthTokenResponseBuilder)? updates]) =>
      (AuthTokenResponseBuilder()..update(updates))._build();

  _$AuthTokenResponse._(
      {required this.doctorId,
      this.preferences,
      required this.accessToken,
      required this.tokenType,
      required this.expiresIn})
      : super._();
  @override
  AuthTokenResponse rebuild(void Function(AuthTokenResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AuthTokenResponseBuilder toBuilder() =>
      AuthTokenResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuthTokenResponse &&
        doctorId == other.doctorId &&
        preferences == other.preferences &&
        accessToken == other.accessToken &&
        tokenType == other.tokenType &&
        expiresIn == other.expiresIn;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, doctorId.hashCode);
    _$hash = $jc(_$hash, preferences.hashCode);
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, tokenType.hashCode);
    _$hash = $jc(_$hash, expiresIn.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AuthTokenResponse')
          ..add('doctorId', doctorId)
          ..add('preferences', preferences)
          ..add('accessToken', accessToken)
          ..add('tokenType', tokenType)
          ..add('expiresIn', expiresIn))
        .toString();
  }
}

class AuthTokenResponseBuilder
    implements Builder<AuthTokenResponse, AuthTokenResponseBuilder> {
  _$AuthTokenResponse? _$v;

  String? _doctorId;
  String? get doctorId => _$this._doctorId;
  set doctorId(String? doctorId) => _$this._doctorId = doctorId;

  MapBuilder<String, JsonObject?>? _preferences;
  MapBuilder<String, JsonObject?> get preferences =>
      _$this._preferences ??= MapBuilder<String, JsonObject?>();
  set preferences(MapBuilder<String, JsonObject?>? preferences) =>
      _$this._preferences = preferences;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  String? _tokenType;
  String? get tokenType => _$this._tokenType;
  set tokenType(String? tokenType) => _$this._tokenType = tokenType;

  int? _expiresIn;
  int? get expiresIn => _$this._expiresIn;
  set expiresIn(int? expiresIn) => _$this._expiresIn = expiresIn;

  AuthTokenResponseBuilder() {
    AuthTokenResponse._defaults(this);
  }

  AuthTokenResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _doctorId = $v.doctorId;
      _preferences = $v.preferences?.toBuilder();
      _accessToken = $v.accessToken;
      _tokenType = $v.tokenType;
      _expiresIn = $v.expiresIn;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AuthTokenResponse other) {
    _$v = other as _$AuthTokenResponse;
  }

  @override
  void update(void Function(AuthTokenResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuthTokenResponse build() => _build();

  _$AuthTokenResponse _build() {
    final _$result = _$v ??
        _$AuthTokenResponse._(
          doctorId: BuiltValueNullFieldError.checkNotNull(
              doctorId, r'AuthTokenResponse', 'doctorId'),
          preferences: _preferences?.build(),
          accessToken: BuiltValueNullFieldError.checkNotNull(
              accessToken, r'AuthTokenResponse', 'accessToken'),
          tokenType: BuiltValueNullFieldError.checkNotNull(
              tokenType, r'AuthTokenResponse', 'tokenType'),
          expiresIn: BuiltValueNullFieldError.checkNotNull(
              expiresIn, r'AuthTokenResponse', 'expiresIn'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
