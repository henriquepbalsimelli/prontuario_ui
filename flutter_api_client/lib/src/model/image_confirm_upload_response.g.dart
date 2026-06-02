// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_confirm_upload_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImageConfirmUploadResponse extends ImageConfirmUploadResponse {
  @override
  final ImageResponse image;

  factory _$ImageConfirmUploadResponse(
          [void Function(ImageConfirmUploadResponseBuilder)? updates]) =>
      (ImageConfirmUploadResponseBuilder()..update(updates))._build();

  _$ImageConfirmUploadResponse._({required this.image}) : super._();
  @override
  ImageConfirmUploadResponse rebuild(
          void Function(ImageConfirmUploadResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImageConfirmUploadResponseBuilder toBuilder() =>
      ImageConfirmUploadResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImageConfirmUploadResponse && image == other.image;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, image.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImageConfirmUploadResponse')
          ..add('image', image))
        .toString();
  }
}

class ImageConfirmUploadResponseBuilder
    implements
        Builder<ImageConfirmUploadResponse, ImageConfirmUploadResponseBuilder> {
  _$ImageConfirmUploadResponse? _$v;

  ImageResponseBuilder? _image;
  ImageResponseBuilder get image => _$this._image ??= ImageResponseBuilder();
  set image(ImageResponseBuilder? image) => _$this._image = image;

  ImageConfirmUploadResponseBuilder() {
    ImageConfirmUploadResponse._defaults(this);
  }

  ImageConfirmUploadResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _image = $v.image.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImageConfirmUploadResponse other) {
    _$v = other as _$ImageConfirmUploadResponse;
  }

  @override
  void update(void Function(ImageConfirmUploadResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImageConfirmUploadResponse build() => _build();

  _$ImageConfirmUploadResponse _build() {
    _$ImageConfirmUploadResponse _$result;
    try {
      _$result = _$v ??
          _$ImageConfirmUploadResponse._(
            image: image.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'image';
        image.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ImageConfirmUploadResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
