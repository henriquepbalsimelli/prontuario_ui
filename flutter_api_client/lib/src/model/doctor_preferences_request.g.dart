// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_preferences_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DoctorPreferencesRequest extends DoctorPreferencesRequest {
  @override
  final DoctorDashboardPreferencesRequest? dashboard;
  @override
  final String theme;

  factory _$DoctorPreferencesRequest(
          [void Function(DoctorPreferencesRequestBuilder)? updates]) =>
      (DoctorPreferencesRequestBuilder()..update(updates))._build();

  _$DoctorPreferencesRequest._({this.dashboard, required this.theme})
      : super._();
  @override
  DoctorPreferencesRequest rebuild(
          void Function(DoctorPreferencesRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DoctorPreferencesRequestBuilder toBuilder() =>
      DoctorPreferencesRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DoctorPreferencesRequest &&
        dashboard == other.dashboard &&
        theme == other.theme;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, dashboard.hashCode);
    _$hash = $jc(_$hash, theme.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DoctorPreferencesRequest')
          ..add('dashboard', dashboard)
          ..add('theme', theme))
        .toString();
  }
}

class DoctorPreferencesRequestBuilder
    implements
        Builder<DoctorPreferencesRequest, DoctorPreferencesRequestBuilder> {
  _$DoctorPreferencesRequest? _$v;

  DoctorDashboardPreferencesRequestBuilder? _dashboard;
  DoctorDashboardPreferencesRequestBuilder get dashboard =>
      _$this._dashboard ??= DoctorDashboardPreferencesRequestBuilder();
  set dashboard(DoctorDashboardPreferencesRequestBuilder? dashboard) =>
      _$this._dashboard = dashboard;

  String? _theme;
  String? get theme => _$this._theme;
  set theme(String? theme) => _$this._theme = theme;

  DoctorPreferencesRequestBuilder() {
    DoctorPreferencesRequest._defaults(this);
  }

  DoctorPreferencesRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _dashboard = $v.dashboard?.toBuilder();
      _theme = $v.theme;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DoctorPreferencesRequest other) {
    _$v = other as _$DoctorPreferencesRequest;
  }

  @override
  void update(void Function(DoctorPreferencesRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DoctorPreferencesRequest build() => _build();

  _$DoctorPreferencesRequest _build() {
    _$DoctorPreferencesRequest _$result;
    try {
      _$result = _$v ??
          _$DoctorPreferencesRequest._(
            dashboard: _dashboard?.build(),
            theme: BuiltValueNullFieldError.checkNotNull(
                theme, r'DoctorPreferencesRequest', 'theme'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'dashboard';
        _dashboard?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DoctorPreferencesRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
