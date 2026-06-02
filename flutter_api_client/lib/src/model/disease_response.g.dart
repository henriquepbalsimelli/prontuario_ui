// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'disease_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DiseaseResponse extends DiseaseResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final String? cid10;
  @override
  final String? description;

  factory _$DiseaseResponse([void Function(DiseaseResponseBuilder)? updates]) =>
      (DiseaseResponseBuilder()..update(updates))._build();

  _$DiseaseResponse._(
      {required this.id, required this.name, this.cid10, this.description})
      : super._();
  @override
  DiseaseResponse rebuild(void Function(DiseaseResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DiseaseResponseBuilder toBuilder() => DiseaseResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DiseaseResponse &&
        id == other.id &&
        name == other.name &&
        cid10 == other.cid10 &&
        description == other.description;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, cid10.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DiseaseResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('cid10', cid10)
          ..add('description', description))
        .toString();
  }
}

class DiseaseResponseBuilder
    implements Builder<DiseaseResponse, DiseaseResponseBuilder> {
  _$DiseaseResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _cid10;
  String? get cid10 => _$this._cid10;
  set cid10(String? cid10) => _$this._cid10 = cid10;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  DiseaseResponseBuilder() {
    DiseaseResponse._defaults(this);
  }

  DiseaseResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _cid10 = $v.cid10;
      _description = $v.description;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DiseaseResponse other) {
    _$v = other as _$DiseaseResponse;
  }

  @override
  void update(void Function(DiseaseResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DiseaseResponse build() => _build();

  _$DiseaseResponse _build() {
    final _$result = _$v ??
        _$DiseaseResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'DiseaseResponse', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'DiseaseResponse', 'name'),
          cid10: cid10,
          description: description,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
