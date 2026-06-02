// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_presigned_url_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImagePresignedUrlResponse extends ImagePresignedUrlResponse {
  @override
  final ImageResponse image;
  @override
  final String uploadUrl;
  @override
  final String method;
  @override
  final int expiresIn;
  @override
  final int maxUploadSizeMb;

  factory _$ImagePresignedUrlResponse(
          [void Function(ImagePresignedUrlResponseBuilder)? updates]) =>
      (ImagePresignedUrlResponseBuilder()..update(updates))._build();

  _$ImagePresignedUrlResponse._(
      {required this.image,
      required this.uploadUrl,
      required this.method,
      required this.expiresIn,
      required this.maxUploadSizeMb})
      : super._();
  @override
  ImagePresignedUrlResponse rebuild(
          void Function(ImagePresignedUrlResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImagePresignedUrlResponseBuilder toBuilder() =>
      ImagePresignedUrlResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImagePresignedUrlResponse &&
        image == other.image &&
        uploadUrl == other.uploadUrl &&
        method == other.method &&
        expiresIn == other.expiresIn &&
        maxUploadSizeMb == other.maxUploadSizeMb;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, image.hashCode);
    _$hash = $jc(_$hash, uploadUrl.hashCode);
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jc(_$hash, expiresIn.hashCode);
    _$hash = $jc(_$hash, maxUploadSizeMb.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImagePresignedUrlResponse')
          ..add('image', image)
          ..add('uploadUrl', uploadUrl)
          ..add('method', method)
          ..add('expiresIn', expiresIn)
          ..add('maxUploadSizeMb', maxUploadSizeMb))
        .toString();
  }
}

class ImagePresignedUrlResponseBuilder
    implements
        Builder<ImagePresignedUrlResponse, ImagePresignedUrlResponseBuilder> {
  _$ImagePresignedUrlResponse? _$v;

  ImageResponseBuilder? _image;
  ImageResponseBuilder get image => _$this._image ??= ImageResponseBuilder();
  set image(ImageResponseBuilder? image) => _$this._image = image;

  String? _uploadUrl;
  String? get uploadUrl => _$this._uploadUrl;
  set uploadUrl(String? uploadUrl) => _$this._uploadUrl = uploadUrl;

  String? _method;
  String? get method => _$this._method;
  set method(String? method) => _$this._method = method;

  int? _expiresIn;
  int? get expiresIn => _$this._expiresIn;
  set expiresIn(int? expiresIn) => _$this._expiresIn = expiresIn;

  int? _maxUploadSizeMb;
  int? get maxUploadSizeMb => _$this._maxUploadSizeMb;
  set maxUploadSizeMb(int? maxUploadSizeMb) =>
      _$this._maxUploadSizeMb = maxUploadSizeMb;

  ImagePresignedUrlResponseBuilder() {
    ImagePresignedUrlResponse._defaults(this);
  }

  ImagePresignedUrlResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _image = $v.image.toBuilder();
      _uploadUrl = $v.uploadUrl;
      _method = $v.method;
      _expiresIn = $v.expiresIn;
      _maxUploadSizeMb = $v.maxUploadSizeMb;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImagePresignedUrlResponse other) {
    _$v = other as _$ImagePresignedUrlResponse;
  }

  @override
  void update(void Function(ImagePresignedUrlResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImagePresignedUrlResponse build() => _build();

  _$ImagePresignedUrlResponse _build() {
    _$ImagePresignedUrlResponse _$result;
    try {
      _$result = _$v ??
          _$ImagePresignedUrlResponse._(
            image: image.build(),
            uploadUrl: BuiltValueNullFieldError.checkNotNull(
                uploadUrl, r'ImagePresignedUrlResponse', 'uploadUrl'),
            method: BuiltValueNullFieldError.checkNotNull(
                method, r'ImagePresignedUrlResponse', 'method'),
            expiresIn: BuiltValueNullFieldError.checkNotNull(
                expiresIn, r'ImagePresignedUrlResponse', 'expiresIn'),
            maxUploadSizeMb: BuiltValueNullFieldError.checkNotNull(
                maxUploadSizeMb,
                r'ImagePresignedUrlResponse',
                'maxUploadSizeMb'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'image';
        image.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ImagePresignedUrlResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
