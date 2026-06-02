// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medication_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MedicationResponse extends MedicationResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final String? activePrinciple;
  @override
  final String? form;
  @override
  final String? notes;

  factory _$MedicationResponse(
          [void Function(MedicationResponseBuilder)? updates]) =>
      (MedicationResponseBuilder()..update(updates))._build();

  _$MedicationResponse._(
      {required this.id,
      required this.name,
      this.activePrinciple,
      this.form,
      this.notes})
      : super._();
  @override
  MedicationResponse rebuild(
          void Function(MedicationResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MedicationResponseBuilder toBuilder() =>
      MedicationResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MedicationResponse &&
        id == other.id &&
        name == other.name &&
        activePrinciple == other.activePrinciple &&
        form == other.form &&
        notes == other.notes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, activePrinciple.hashCode);
    _$hash = $jc(_$hash, form.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MedicationResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('activePrinciple', activePrinciple)
          ..add('form', form)
          ..add('notes', notes))
        .toString();
  }
}

class MedicationResponseBuilder
    implements Builder<MedicationResponse, MedicationResponseBuilder> {
  _$MedicationResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _activePrinciple;
  String? get activePrinciple => _$this._activePrinciple;
  set activePrinciple(String? activePrinciple) =>
      _$this._activePrinciple = activePrinciple;

  String? _form;
  String? get form => _$this._form;
  set form(String? form) => _$this._form = form;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  MedicationResponseBuilder() {
    MedicationResponse._defaults(this);
  }

  MedicationResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _activePrinciple = $v.activePrinciple;
      _form = $v.form;
      _notes = $v.notes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MedicationResponse other) {
    _$v = other as _$MedicationResponse;
  }

  @override
  void update(void Function(MedicationResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MedicationResponse build() => _build();

  _$MedicationResponse _build() {
    final _$result = _$v ??
        _$MedicationResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'MedicationResponse', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'MedicationResponse', 'name'),
          activePrinciple: activePrinciple,
          form: form,
          notes: notes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
