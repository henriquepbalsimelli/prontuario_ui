// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'disease_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DiseaseCreateRequest extends DiseaseCreateRequest {
  @override
  final String name;
  @override
  final String? cid10;
  @override
  final String? description;

  factory _$DiseaseCreateRequest(
          [void Function(DiseaseCreateRequestBuilder)? updates]) =>
      (DiseaseCreateRequestBuilder()..update(updates))._build();

  _$DiseaseCreateRequest._({required this.name, this.cid10, this.description})
      : super._();
  @override
  DiseaseCreateRequest rebuild(
          void Function(DiseaseCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DiseaseCreateRequestBuilder toBuilder() =>
      DiseaseCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DiseaseCreateRequest &&
        name == other.name &&
        cid10 == other.cid10 &&
        description == other.description;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, cid10.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DiseaseCreateRequest')
          ..add('name', name)
          ..add('cid10', cid10)
          ..add('description', description))
        .toString();
  }
}

class DiseaseCreateRequestBuilder
    implements Builder<DiseaseCreateRequest, DiseaseCreateRequestBuilder> {
  _$DiseaseCreateRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _cid10;
  String? get cid10 => _$this._cid10;
  set cid10(String? cid10) => _$this._cid10 = cid10;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  DiseaseCreateRequestBuilder() {
    DiseaseCreateRequest._defaults(this);
  }

  DiseaseCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _cid10 = $v.cid10;
      _description = $v.description;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DiseaseCreateRequest other) {
    _$v = other as _$DiseaseCreateRequest;
  }

  @override
  void update(void Function(DiseaseCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DiseaseCreateRequest build() => _build();

  _$DiseaseCreateRequest _build() {
    final _$result = _$v ??
        _$DiseaseCreateRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'DiseaseCreateRequest', 'name'),
          cid10: cid10,
          description: description,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
