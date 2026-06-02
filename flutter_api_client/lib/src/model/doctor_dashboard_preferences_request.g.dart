// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_dashboard_preferences_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DoctorDashboardPreferencesRequest
    extends DoctorDashboardPreferencesRequest {
  @override
  final BuiltList<String>? itemOrder;

  factory _$DoctorDashboardPreferencesRequest(
          [void Function(DoctorDashboardPreferencesRequestBuilder)? updates]) =>
      (DoctorDashboardPreferencesRequestBuilder()..update(updates))._build();

  _$DoctorDashboardPreferencesRequest._({this.itemOrder}) : super._();
  @override
  DoctorDashboardPreferencesRequest rebuild(
          void Function(DoctorDashboardPreferencesRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DoctorDashboardPreferencesRequestBuilder toBuilder() =>
      DoctorDashboardPreferencesRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DoctorDashboardPreferencesRequest &&
        itemOrder == other.itemOrder;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemOrder.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DoctorDashboardPreferencesRequest')
          ..add('itemOrder', itemOrder))
        .toString();
  }
}

class DoctorDashboardPreferencesRequestBuilder
    implements
        Builder<DoctorDashboardPreferencesRequest,
            DoctorDashboardPreferencesRequestBuilder> {
  _$DoctorDashboardPreferencesRequest? _$v;

  ListBuilder<String>? _itemOrder;
  ListBuilder<String> get itemOrder =>
      _$this._itemOrder ??= ListBuilder<String>();
  set itemOrder(ListBuilder<String>? itemOrder) =>
      _$this._itemOrder = itemOrder;

  DoctorDashboardPreferencesRequestBuilder() {
    DoctorDashboardPreferencesRequest._defaults(this);
  }

  DoctorDashboardPreferencesRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemOrder = $v.itemOrder?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DoctorDashboardPreferencesRequest other) {
    _$v = other as _$DoctorDashboardPreferencesRequest;
  }

  @override
  void update(
      void Function(DoctorDashboardPreferencesRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DoctorDashboardPreferencesRequest build() => _build();

  _$DoctorDashboardPreferencesRequest _build() {
    _$DoctorDashboardPreferencesRequest _$result;
    try {
      _$result = _$v ??
          _$DoctorDashboardPreferencesRequest._(
            itemOrder: _itemOrder?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'itemOrder';
        _itemOrder?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DoctorDashboardPreferencesRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
