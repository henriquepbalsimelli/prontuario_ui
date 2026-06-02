// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_presigned_url_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImagePresignedUrlRequest extends ImagePresignedUrlRequest {
  @override
  final String patientId;
  @override
  final String? consultationId;
  @override
  final String fileName;
  @override
  final String contentType;
  @override
  final String? imageType;
  @override
  final String? bodyRegion;
  @override
  final num? coordX;
  @override
  final num? coordY;

  factory _$ImagePresignedUrlRequest(
          [void Function(ImagePresignedUrlRequestBuilder)? updates]) =>
      (ImagePresignedUrlRequestBuilder()..update(updates))._build();

  _$ImagePresignedUrlRequest._(
      {required this.patientId,
      this.consultationId,
      required this.fileName,
      required this.contentType,
      this.imageType,
      this.bodyRegion,
      this.coordX,
      this.coordY})
      : super._();
  @override
  ImagePresignedUrlRequest rebuild(
          void Function(ImagePresignedUrlRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImagePresignedUrlRequestBuilder toBuilder() =>
      ImagePresignedUrlRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImagePresignedUrlRequest &&
        patientId == other.patientId &&
        consultationId == other.consultationId &&
        fileName == other.fileName &&
        contentType == other.contentType &&
        imageType == other.imageType &&
        bodyRegion == other.bodyRegion &&
        coordX == other.coordX &&
        coordY == other.coordY;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, patientId.hashCode);
    _$hash = $jc(_$hash, consultationId.hashCode);
    _$hash = $jc(_$hash, fileName.hashCode);
    _$hash = $jc(_$hash, contentType.hashCode);
    _$hash = $jc(_$hash, imageType.hashCode);
    _$hash = $jc(_$hash, bodyRegion.hashCode);
    _$hash = $jc(_$hash, coordX.hashCode);
    _$hash = $jc(_$hash, coordY.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImagePresignedUrlRequest')
          ..add('patientId', patientId)
          ..add('consultationId', consultationId)
          ..add('fileName', fileName)
          ..add('contentType', contentType)
          ..add('imageType', imageType)
          ..add('bodyRegion', bodyRegion)
          ..add('coordX', coordX)
          ..add('coordY', coordY))
        .toString();
  }
}

class ImagePresignedUrlRequestBuilder
    implements
        Builder<ImagePresignedUrlRequest, ImagePresignedUrlRequestBuilder> {
  _$ImagePresignedUrlRequest? _$v;

  String? _patientId;
  String? get patientId => _$this._patientId;
  set patientId(String? patientId) => _$this._patientId = patientId;

  String? _consultationId;
  String? get consultationId => _$this._consultationId;
  set consultationId(String? consultationId) =>
      _$this._consultationId = consultationId;

  String? _fileName;
  String? get fileName => _$this._fileName;
  set fileName(String? fileName) => _$this._fileName = fileName;

  String? _contentType;
  String? get contentType => _$this._contentType;
  set contentType(String? contentType) => _$this._contentType = contentType;

  String? _imageType;
  String? get imageType => _$this._imageType;
  set imageType(String? imageType) => _$this._imageType = imageType;

  String? _bodyRegion;
  String? get bodyRegion => _$this._bodyRegion;
  set bodyRegion(String? bodyRegion) => _$this._bodyRegion = bodyRegion;

  num? _coordX;
  num? get coordX => _$this._coordX;
  set coordX(num? coordX) => _$this._coordX = coordX;

  num? _coordY;
  num? get coordY => _$this._coordY;
  set coordY(num? coordY) => _$this._coordY = coordY;

  ImagePresignedUrlRequestBuilder() {
    ImagePresignedUrlRequest._defaults(this);
  }

  ImagePresignedUrlRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _patientId = $v.patientId;
      _consultationId = $v.consultationId;
      _fileName = $v.fileName;
      _contentType = $v.contentType;
      _imageType = $v.imageType;
      _bodyRegion = $v.bodyRegion;
      _coordX = $v.coordX;
      _coordY = $v.coordY;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImagePresignedUrlRequest other) {
    _$v = other as _$ImagePresignedUrlRequest;
  }

  @override
  void update(void Function(ImagePresignedUrlRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImagePresignedUrlRequest build() => _build();

  _$ImagePresignedUrlRequest _build() {
    final _$result = _$v ??
        _$ImagePresignedUrlRequest._(
          patientId: BuiltValueNullFieldError.checkNotNull(
              patientId, r'ImagePresignedUrlRequest', 'patientId'),
          consultationId: consultationId,
          fileName: BuiltValueNullFieldError.checkNotNull(
              fileName, r'ImagePresignedUrlRequest', 'fileName'),
          contentType: BuiltValueNullFieldError.checkNotNull(
              contentType, r'ImagePresignedUrlRequest', 'contentType'),
          imageType: imageType,
          bodyRegion: bodyRegion,
          coordX: coordX,
          coordY: coordY,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
