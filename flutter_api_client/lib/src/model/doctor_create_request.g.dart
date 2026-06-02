// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DoctorCreateRequest extends DoctorCreateRequest {
  @override
  final String name;
  @override
  final String email;
  @override
  final String password;

  factory _$DoctorCreateRequest(
          [void Function(DoctorCreateRequestBuilder)? updates]) =>
      (DoctorCreateRequestBuilder()..update(updates))._build();

  _$DoctorCreateRequest._(
      {required this.name, required this.email, required this.password})
      : super._();
  @override
  DoctorCreateRequest rebuild(
          void Function(DoctorCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DoctorCreateRequestBuilder toBuilder() =>
      DoctorCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DoctorCreateRequest &&
        name == other.name &&
        email == other.email &&
        password == other.password;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DoctorCreateRequest')
          ..add('name', name)
          ..add('email', email)
          ..add('password', password))
        .toString();
  }
}

class DoctorCreateRequestBuilder
    implements Builder<DoctorCreateRequest, DoctorCreateRequestBuilder> {
  _$DoctorCreateRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  DoctorCreateRequestBuilder() {
    DoctorCreateRequest._defaults(this);
  }

  DoctorCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _email = $v.email;
      _password = $v.password;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DoctorCreateRequest other) {
    _$v = other as _$DoctorCreateRequest;
  }

  @override
  void update(void Function(DoctorCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DoctorCreateRequest build() => _build();

  _$DoctorCreateRequest _build() {
    final _$result = _$v ??
        _$DoctorCreateRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'DoctorCreateRequest', 'name'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'DoctorCreateRequest', 'email'),
          password: BuiltValueNullFieldError.checkNotNull(
              password, r'DoctorCreateRequest', 'password'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
