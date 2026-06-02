// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PatientUpdateRequest extends PatientUpdateRequest {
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

  factory _$PatientUpdateRequest(
          [void Function(PatientUpdateRequestBuilder)? updates]) =>
      (PatientUpdateRequestBuilder()..update(updates))._build();

  _$PatientUpdateRequest._(
      {required this.name, this.birthDate, this.gender, this.phone, this.notes})
      : super._();
  @override
  PatientUpdateRequest rebuild(
          void Function(PatientUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PatientUpdateRequestBuilder toBuilder() =>
      PatientUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PatientUpdateRequest &&
        name == other.name &&
        birthDate == other.birthDate &&
        gender == other.gender &&
        phone == other.phone &&
        notes == other.notes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jc(_$hash, gender.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PatientUpdateRequest')
          ..add('name', name)
          ..add('birthDate', birthDate)
          ..add('gender', gender)
          ..add('phone', phone)
          ..add('notes', notes))
        .toString();
  }
}

class PatientUpdateRequestBuilder
    implements Builder<PatientUpdateRequest, PatientUpdateRequestBuilder> {
  _$PatientUpdateRequest? _$v;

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

  PatientUpdateRequestBuilder() {
    PatientUpdateRequest._defaults(this);
  }

  PatientUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _birthDate = $v.birthDate;
      _gender = $v.gender;
      _phone = $v.phone;
      _notes = $v.notes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PatientUpdateRequest other) {
    _$v = other as _$PatientUpdateRequest;
  }

  @override
  void update(void Function(PatientUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PatientUpdateRequest build() => _build();

  _$PatientUpdateRequest _build() {
    final _$result = _$v ??
        _$PatientUpdateRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PatientUpdateRequest', 'name'),
          birthDate: birthDate,
          gender: gender,
          phone: phone,
          notes: notes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
