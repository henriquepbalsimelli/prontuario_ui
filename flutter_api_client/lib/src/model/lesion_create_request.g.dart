// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesion_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LesionCreateRequest extends LesionCreateRequest {
  @override
  final String? label;
  @override
  final String? bodyRegion;
  @override
  final num? coordX;
  @override
  final num? coordY;
  @override
  final String? status;
  @override
  final String? notes;

  factory _$LesionCreateRequest(
          [void Function(LesionCreateRequestBuilder)? updates]) =>
      (LesionCreateRequestBuilder()..update(updates))._build();

  _$LesionCreateRequest._(
      {this.label,
      this.bodyRegion,
      this.coordX,
      this.coordY,
      this.status,
      this.notes})
      : super._();
  @override
  LesionCreateRequest rebuild(
          void Function(LesionCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LesionCreateRequestBuilder toBuilder() =>
      LesionCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LesionCreateRequest &&
        label == other.label &&
        bodyRegion == other.bodyRegion &&
        coordX == other.coordX &&
        coordY == other.coordY &&
        status == other.status &&
        notes == other.notes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, bodyRegion.hashCode);
    _$hash = $jc(_$hash, coordX.hashCode);
    _$hash = $jc(_$hash, coordY.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LesionCreateRequest')
          ..add('label', label)
          ..add('bodyRegion', bodyRegion)
          ..add('coordX', coordX)
          ..add('coordY', coordY)
          ..add('status', status)
          ..add('notes', notes))
        .toString();
  }
}

class LesionCreateRequestBuilder
    implements Builder<LesionCreateRequest, LesionCreateRequestBuilder> {
  _$LesionCreateRequest? _$v;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  String? _bodyRegion;
  String? get bodyRegion => _$this._bodyRegion;
  set bodyRegion(String? bodyRegion) => _$this._bodyRegion = bodyRegion;

  num? _coordX;
  num? get coordX => _$this._coordX;
  set coordX(num? coordX) => _$this._coordX = coordX;

  num? _coordY;
  num? get coordY => _$this._coordY;
  set coordY(num? coordY) => _$this._coordY = coordY;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  LesionCreateRequestBuilder() {
    LesionCreateRequest._defaults(this);
  }

  LesionCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _label = $v.label;
      _bodyRegion = $v.bodyRegion;
      _coordX = $v.coordX;
      _coordY = $v.coordY;
      _status = $v.status;
      _notes = $v.notes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LesionCreateRequest other) {
    _$v = other as _$LesionCreateRequest;
  }

  @override
  void update(void Function(LesionCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LesionCreateRequest build() => _build();

  _$LesionCreateRequest _build() {
    final _$result = _$v ??
        _$LesionCreateRequest._(
          label: label,
          bodyRegion: bodyRegion,
          coordX: coordX,
          coordY: coordY,
          status: status,
          notes: notes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
