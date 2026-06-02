// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_preferences_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DoctorPreferencesResponse extends DoctorPreferencesResponse {
  @override
  final String doctorId;
  @override
  final BuiltMap<String, JsonObject?> preferences;

  factory _$DoctorPreferencesResponse(
          [void Function(DoctorPreferencesResponseBuilder)? updates]) =>
      (DoctorPreferencesResponseBuilder()..update(updates))._build();

  _$DoctorPreferencesResponse._(
      {required this.doctorId, required this.preferences})
      : super._();
  @override
  DoctorPreferencesResponse rebuild(
          void Function(DoctorPreferencesResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DoctorPreferencesResponseBuilder toBuilder() =>
      DoctorPreferencesResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DoctorPreferencesResponse &&
        doctorId == other.doctorId &&
        preferences == other.preferences;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, doctorId.hashCode);
    _$hash = $jc(_$hash, preferences.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DoctorPreferencesResponse')
          ..add('doctorId', doctorId)
          ..add('preferences', preferences))
        .toString();
  }
}

class DoctorPreferencesResponseBuilder
    implements
        Builder<DoctorPreferencesResponse, DoctorPreferencesResponseBuilder> {
  _$DoctorPreferencesResponse? _$v;

  String? _doctorId;
  String? get doctorId => _$this._doctorId;
  set doctorId(String? doctorId) => _$this._doctorId = doctorId;

  MapBuilder<String, JsonObject?>? _preferences;
  MapBuilder<String, JsonObject?> get preferences =>
      _$this._preferences ??= MapBuilder<String, JsonObject?>();
  set preferences(MapBuilder<String, JsonObject?>? preferences) =>
      _$this._preferences = preferences;

  DoctorPreferencesResponseBuilder() {
    DoctorPreferencesResponse._defaults(this);
  }

  DoctorPreferencesResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _doctorId = $v.doctorId;
      _preferences = $v.preferences.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DoctorPreferencesResponse other) {
    _$v = other as _$DoctorPreferencesResponse;
  }

  @override
  void update(void Function(DoctorPreferencesResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DoctorPreferencesResponse build() => _build();

  _$DoctorPreferencesResponse _build() {
    _$DoctorPreferencesResponse _$result;
    try {
      _$result = _$v ??
          _$DoctorPreferencesResponse._(
            doctorId: BuiltValueNullFieldError.checkNotNull(
                doctorId, r'DoctorPreferencesResponse', 'doctorId'),
            preferences: preferences.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'preferences';
        preferences.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DoctorPreferencesResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
