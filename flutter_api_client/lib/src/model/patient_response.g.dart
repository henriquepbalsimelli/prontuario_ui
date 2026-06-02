// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PatientResponse extends PatientResponse {
  @override
  final String id;
  @override
  final String doctorId;
  @override
  final String name;
  @override
  final Date? birthDate;
  @override
  final String? gender;
  @override
  final String? phone;
  @override
  final String? notes;
  @override
  final DateTime? createdAt;

  factory _$PatientResponse([void Function(PatientResponseBuilder)? updates]) =>
      (PatientResponseBuilder()..update(updates))._build();

  _$PatientResponse._(
      {required this.id,
      required this.doctorId,
      required this.name,
      this.birthDate,
      this.gender,
      this.phone,
      this.notes,
      this.createdAt})
      : super._();
  @override
  PatientResponse rebuild(void Function(PatientResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PatientResponseBuilder toBuilder() => PatientResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PatientResponse &&
        id == other.id &&
        doctorId == other.doctorId &&
        name == other.name &&
        birthDate == other.birthDate &&
        gender == other.gender &&
        phone == other.phone &&
        notes == other.notes &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, doctorId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jc(_$hash, gender.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PatientResponse')
          ..add('id', id)
          ..add('doctorId', doctorId)
          ..add('name', name)
          ..add('birthDate', birthDate)
          ..add('gender', gender)
          ..add('phone', phone)
          ..add('notes', notes)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class PatientResponseBuilder
    implements Builder<PatientResponse, PatientResponseBuilder> {
  _$PatientResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _doctorId;
  String? get doctorId => _$this._doctorId;
  set doctorId(String? doctorId) => _$this._doctorId = doctorId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  Date? _birthDate;
  Date? get birthDate => _$this._birthDate;
  set birthDate(Date? birthDate) => _$this._birthDate = birthDate;

  String? _gender;
  String? get gender => _$this._gender;
  set gender(String? gender) => _$this._gender = gender;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  PatientResponseBuilder() {
    PatientResponse._defaults(this);
  }

  PatientResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _doctorId = $v.doctorId;
      _name = $v.name;
      _birthDate = $v.birthDate;
      _gender = $v.gender;
      _phone = $v.phone;
      _notes = $v.notes;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PatientResponse other) {
    _$v = other as _$PatientResponse;
  }

  @override
  void update(void Function(PatientResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PatientResponse build() => _build();

  _$PatientResponse _build() {
    final _$result = _$v ??
        _$PatientResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'PatientResponse', 'id'),
          doctorId: BuiltValueNullFieldError.checkNotNull(
              doctorId, r'PatientResponse', 'doctorId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PatientResponse', 'name'),
          birthDate: birthDate,
          gender: gender,
          phone: phone,
          notes: notes,
          createdAt: createdAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
