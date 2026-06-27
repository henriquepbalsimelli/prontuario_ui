// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consultation_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConsultationCreateRequest extends ConsultationCreateRequest {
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

  factory _$ConsultationCreateRequest(
          [void Function(ConsultationCreateRequestBuilder)? updates]) =>
      (ConsultationCreateRequestBuilder()..update(updates))._build();

  _$ConsultationCreateRequest._(
      {this.consultationDate,
      this.diagnosis,
      this.notes,
      this.chiefComplaint,
      this.physicalExam,
      this.conduct})
      : super._();
  @override
  ConsultationCreateRequest rebuild(
          void Function(ConsultationCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConsultationCreateRequestBuilder toBuilder() =>
      ConsultationCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConsultationCreateRequest &&
        consultationDate == other.consultationDate &&
        diagnosis == other.diagnosis &&
        notes == other.notes &&
        chiefComplaint == other.chiefComplaint &&
        physicalExam == other.physicalExam &&
        conduct == other.conduct;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, consultationDate.hashCode);
    _$hash = $jc(_$hash, diagnosis.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, chiefComplaint.hashCode);
    _$hash = $jc(_$hash, physicalExam.hashCode);
    _$hash = $jc(_$hash, conduct.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConsultationCreateRequest')
          ..add('consultationDate', consultationDate)
          ..add('diagnosis', diagnosis)
          ..add('notes', notes)
          ..add('chiefComplaint', chiefComplaint)
          ..add('physicalExam', physicalExam)
          ..add('conduct', conduct))
        .toString();
  }
}

class ConsultationCreateRequestBuilder
    implements
        Builder<ConsultationCreateRequest, ConsultationCreateRequestBuilder> {
  _$ConsultationCreateRequest? _$v;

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

  ConsultationCreateRequestBuilder() {
    ConsultationCreateRequest._defaults(this);
  }

  ConsultationCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _consultationDate = $v.consultationDate;
      _diagnosis = $v.diagnosis;
      _notes = $v.notes;
      _chiefComplaint = $v.chiefComplaint;
      _physicalExam = $v.physicalExam;
      _conduct = $v.conduct;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConsultationCreateRequest other) {
    _$v = other as _$ConsultationCreateRequest;
  }

  @override
  void update(void Function(ConsultationCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConsultationCreateRequest build() => _build();

  _$ConsultationCreateRequest _build() {
    final _$result = _$v ??
        _$ConsultationCreateRequest._(
          consultationDate: consultationDate,
          diagnosis: diagnosis,
          notes: notes,
          chiefComplaint: chiefComplaint,
          physicalExam: physicalExam,
          conduct: conduct,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
