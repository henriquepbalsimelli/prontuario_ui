// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DoctorResponse extends DoctorResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final String email;
  @override
  final BuiltMap<String, JsonObject?>? preferences;
  @override
  final DateTime? createdAt;

  factory _$DoctorResponse([void Function(DoctorResponseBuilder)? updates]) =>
      (DoctorResponseBuilder()..update(updates))._build();

  _$DoctorResponse._(
      {required this.id,
      required this.name,
      required this.email,
      this.preferences,
      this.createdAt})
      : super._();
  @override
  DoctorResponse rebuild(void Function(DoctorResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DoctorResponseBuilder toBuilder() => DoctorResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DoctorResponse &&
        id == other.id &&
        name == other.name &&
        email == other.email &&
        preferences == other.preferences &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, preferences.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DoctorResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('email', email)
          ..add('preferences', preferences)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class DoctorResponseBuilder
    implements Builder<DoctorResponse, DoctorResponseBuilder> {
  _$DoctorResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  MapBuilder<String, JsonObject?>? _preferences;
  MapBuilder<String, JsonObject?> get preferences =>
      _$this._preferences ??= MapBuilder<String, JsonObject?>();
  set preferences(MapBuilder<String, JsonObject?>? preferences) =>
      _$this._preferences = preferences;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DoctorResponseBuilder() {
    DoctorResponse._defaults(this);
  }

  DoctorResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _email = $v.email;
      _preferences = $v.preferences?.toBuilder();
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DoctorResponse other) {
    _$v = other as _$DoctorResponse;
  }

  @override
  void update(void Function(DoctorResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DoctorResponse build() => _build();

  _$DoctorResponse _build() {
    _$DoctorResponse _$result;
    try {
      _$result = _$v ??
          _$DoctorResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'DoctorResponse', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'DoctorResponse', 'name'),
            email: BuiltValueNullFieldError.checkNotNull(
                email, r'DoctorResponse', 'email'),
            preferences: _preferences?.build(),
            createdAt: createdAt,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'preferences';
        _preferences?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DoctorResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
