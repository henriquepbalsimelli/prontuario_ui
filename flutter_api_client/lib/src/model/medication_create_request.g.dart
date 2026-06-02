// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medication_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MedicationCreateRequest extends MedicationCreateRequest {
  @override
  final String name;
  @override
  final String? activePrinciple;
  @override
  final String? form;
  @override
  final String? notes;

  factory _$MedicationCreateRequest(
          [void Function(MedicationCreateRequestBuilder)? updates]) =>
      (MedicationCreateRequestBuilder()..update(updates))._build();

  _$MedicationCreateRequest._(
      {required this.name, this.activePrinciple, this.form, this.notes})
      : super._();
  @override
  MedicationCreateRequest rebuild(
          void Function(MedicationCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MedicationCreateRequestBuilder toBuilder() =>
      MedicationCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MedicationCreateRequest &&
        name == other.name &&
        activePrinciple == other.activePrinciple &&
        form == other.form &&
        notes == other.notes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, activePrinciple.hashCode);
    _$hash = $jc(_$hash, form.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MedicationCreateRequest')
          ..add('name', name)
          ..add('activePrinciple', activePrinciple)
          ..add('form', form)
          ..add('notes', notes))
        .toString();
  }
}

class MedicationCreateRequestBuilder
    implements
        Builder<MedicationCreateRequest, MedicationCreateRequestBuilder> {
  _$MedicationCreateRequest? _$v;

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

  MedicationCreateRequestBuilder() {
    MedicationCreateRequest._defaults(this);
  }

  MedicationCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _activePrinciple = $v.activePrinciple;
      _form = $v.form;
      _notes = $v.notes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MedicationCreateRequest other) {
    _$v = other as _$MedicationCreateRequest;
  }

  @override
  void update(void Function(MedicationCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MedicationCreateRequest build() => _build();

  _$MedicationCreateRequest _build() {
    final _$result = _$v ??
        _$MedicationCreateRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'MedicationCreateRequest', 'name'),
          activePrinciple: activePrinciple,
          form: form,
          notes: notes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
