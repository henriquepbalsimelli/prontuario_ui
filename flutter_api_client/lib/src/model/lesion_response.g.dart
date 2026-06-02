// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesion_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LesionResponse extends LesionResponse {
  @override
  final String id;
  @override
  final String doctorId;
  @override
  final String patientId;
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
  @override
  final DateTime? createdAt;

  factory _$LesionResponse([void Function(LesionResponseBuilder)? updates]) =>
      (LesionResponseBuilder()..update(updates))._build();

  _$LesionResponse._(
      {required this.id,
      required this.doctorId,
      required this.patientId,
      this.label,
      this.bodyRegion,
      this.coordX,
      this.coordY,
      this.status,
      this.notes,
      this.createdAt})
      : super._();
  @override
  LesionResponse rebuild(void Function(LesionResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LesionResponseBuilder toBuilder() => LesionResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LesionResponse &&
        id == other.id &&
        doctorId == other.doctorId &&
        patientId == other.patientId &&
        label == other.label &&
        bodyRegion == other.bodyRegion &&
        coordX == other.coordX &&
        coordY == other.coordY &&
        status == other.status &&
        notes == other.notes &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, doctorId.hashCode);
    _$hash = $jc(_$hash, patientId.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, bodyRegion.hashCode);
    _$hash = $jc(_$hash, coordX.hashCode);
    _$hash = $jc(_$hash, coordY.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LesionResponse')
          ..add('id', id)
          ..add('doctorId', doctorId)
          ..add('patientId', patientId)
          ..add('label', label)
          ..add('bodyRegion', bodyRegion)
          ..add('coordX', coordX)
          ..add('coordY', coordY)
          ..add('status', status)
          ..add('notes', notes)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class LesionResponseBuilder
    implements Builder<LesionResponse, LesionResponseBuilder> {
  _$LesionResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _doctorId;
  String? get doctorId => _$this._doctorId;
  set doctorId(String? doctorId) => _$this._doctorId = doctorId;

  String? _patientId;
  String? get patientId => _$this._patientId;
  set patientId(String? patientId) => _$this._patientId = patientId;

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

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  LesionResponseBuilder() {
    LesionResponse._defaults(this);
  }

  LesionResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _doctorId = $v.doctorId;
      _patientId = $v.patientId;
      _label = $v.label;
      _bodyRegion = $v.bodyRegion;
      _coordX = $v.coordX;
      _coordY = $v.coordY;
      _status = $v.status;
      _notes = $v.notes;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LesionResponse other) {
    _$v = other as _$LesionResponse;
  }

  @override
  void update(void Function(LesionResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LesionResponse build() => _build();

  _$LesionResponse _build() {
    final _$result = _$v ??
        _$LesionResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'LesionResponse', 'id'),
          doctorId: BuiltValueNullFieldError.checkNotNull(
              doctorId, r'LesionResponse', 'doctorId'),
          patientId: BuiltValueNullFieldError.checkNotNull(
              patientId, r'LesionResponse', 'patientId'),
          label: label,
          bodyRegion: bodyRegion,
          coordX: coordX,
          coordY: coordY,
          status: status,
          notes: notes,
          createdAt: createdAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
