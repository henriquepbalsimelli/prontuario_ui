// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consultation_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConsultationResponse extends ConsultationResponse {
  @override
  final String id;
  @override
  final String doctorId;
  @override
  final String patientId;
  @override
  final Date? consultationDate;
  @override
  final String? diagnosis;
  @override
  final String? notes;
  @override
  final String? chiefComplaint;
  @override
  final String? physicalExam;
  @override
  final String? conduct;
  @override
  final DateTime? createdAt;

  factory _$ConsultationResponse(
          [void Function(ConsultationResponseBuilder)? updates]) =>
      (ConsultationResponseBuilder()..update(updates))._build();

  _$ConsultationResponse._(
      {required this.id,
      required this.doctorId,
      required this.patientId,
      this.consultationDate,
      this.diagnosis,
      this.notes,
      this.chiefComplaint,
      this.physicalExam,
      this.conduct,
      this.createdAt})
      : super._();
  @override
  ConsultationResponse rebuild(
          void Function(ConsultationResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConsultationResponseBuilder toBuilder() =>
      ConsultationResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConsultationResponse &&
        id == other.id &&
        doctorId == other.doctorId &&
        patientId == other.patientId &&
        consultationDate == other.consultationDate &&
        diagnosis == other.diagnosis &&
        notes == other.notes &&
        chiefComplaint == other.chiefComplaint &&
        physicalExam == other.physicalExam &&
        conduct == other.conduct &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, doctorId.hashCode);
    _$hash = $jc(_$hash, patientId.hashCode);
    _$hash = $jc(_$hash, consultationDate.hashCode);
    _$hash = $jc(_$hash, diagnosis.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, chiefComplaint.hashCode);
    _$hash = $jc(_$hash, physicalExam.hashCode);
    _$hash = $jc(_$hash, conduct.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConsultationResponse')
          ..add('id', id)
          ..add('doctorId', doctorId)
          ..add('patientId', patientId)
          ..add('consultationDate', consultationDate)
          ..add('diagnosis', diagnosis)
          ..add('notes', notes)
          ..add('chiefComplaint', chiefComplaint)
          ..add('physicalExam', physicalExam)
          ..add('conduct', conduct)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class ConsultationResponseBuilder
    implements Builder<ConsultationResponse, ConsultationResponseBuilder> {
  _$ConsultationResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _doctorId;
  String? get doctorId => _$this._doctorId;
  set doctorId(String? doctorId) => _$this._doctorId = doctorId;

  String? _patientId;
  String? get patientId => _$this._patientId;
  set patientId(String? patientId) => _$this._patientId = patientId;

  Date? _consultationDate;
  Date? get consultationDate => _$this._consultationDate;
  set consultationDate(Date? consultationDate) =>
      _$this._consultationDate = consultationDate;

  String? _diagnosis;
  String? get diagnosis => _$this._diagnosis;
  set diagnosis(String? diagnosis) => _$this._diagnosis = diagnosis;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  String? _chiefComplaint;
  String? get chiefComplaint => _$this._chiefComplaint;
  set chiefComplaint(String? chiefComplaint) =>
      _$this._chiefComplaint = chiefComplaint;

  String? _physicalExam;
  String? get physicalExam => _$this._physicalExam;
  set physicalExam(String? physicalExam) => _$this._physicalExam = physicalExam;

  String? _conduct;
  String? get conduct => _$this._conduct;
  set conduct(String? conduct) => _$this._conduct = conduct;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ConsultationResponseBuilder() {
    ConsultationResponse._defaults(this);
  }

  ConsultationResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _doctorId = $v.doctorId;
      _patientId = $v.patientId;
      _consultationDate = $v.consultationDate;
      _diagnosis = $v.diagnosis;
      _notes = $v.notes;
      _chiefComplaint = $v.chiefComplaint;
      _physicalExam = $v.physicalExam;
      _conduct = $v.conduct;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConsultationResponse other) {
    _$v = other as _$ConsultationResponse;
  }

  @override
  void update(void Function(ConsultationResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConsultationResponse build() => _build();

  _$ConsultationResponse _build() {
    final _$result = _$v ??
        _$ConsultationResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'ConsultationResponse', 'id'),
          doctorId: BuiltValueNullFieldError.checkNotNull(
              doctorId, r'ConsultationResponse', 'doctorId'),
          patientId: BuiltValueNullFieldError.checkNotNull(
              patientId, r'ConsultationResponse', 'patientId'),
          consultationDate: consultationDate,
          diagnosis: diagnosis,
          notes: notes,
          chiefComplaint: chiefComplaint,
          physicalExam: physicalExam,
          conduct: conduct,
          createdAt: createdAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
