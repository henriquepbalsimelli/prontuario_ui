// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImageResponse extends ImageResponse {
  @override
  final String id;
  @override
  final String doctorId;
  @override
  final String patientId;
  @override
  final String? consultationId;
  @override
  final String s3Key;
  @override
  final String? type;
  @override
  final String? bodyRegion;
  @override
  final num? coordX;
  @override
  final num? coordY;
  @override
  final String uploadStatus;
  @override
  final DateTime? uploadedAt;
  @override
  final int? fileSizeBytes;
  @override
  final String? etag;
  @override
  final DateTime? createdAt;

  factory _$ImageResponse([void Function(ImageResponseBuilder)? updates]) =>
      (ImageResponseBuilder()..update(updates))._build();

  _$ImageResponse._(
      {required this.id,
      required this.doctorId,
      required this.patientId,
      this.consultationId,
      required this.s3Key,
      this.type,
      this.bodyRegion,
      this.coordX,
      this.coordY,
      required this.uploadStatus,
      this.uploadedAt,
      this.fileSizeBytes,
      this.etag,
      this.createdAt})
      : super._();
  @override
  ImageResponse rebuild(void Function(ImageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImageResponseBuilder toBuilder() => ImageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImageResponse &&
        id == other.id &&
        doctorId == other.doctorId &&
        patientId == other.patientId &&
        consultationId == other.consultationId &&
        s3Key == other.s3Key &&
        type == other.type &&
        bodyRegion == other.bodyRegion &&
        coordX == other.coordX &&
        coordY == other.coordY &&
        uploadStatus == other.uploadStatus &&
        uploadedAt == other.uploadedAt &&
        fileSizeBytes == other.fileSizeBytes &&
        etag == other.etag &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, doctorId.hashCode);
    _$hash = $jc(_$hash, patientId.hashCode);
    _$hash = $jc(_$hash, consultationId.hashCode);
    _$hash = $jc(_$hash, s3Key.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, bodyRegion.hashCode);
    _$hash = $jc(_$hash, coordX.hashCode);
    _$hash = $jc(_$hash, coordY.hashCode);
    _$hash = $jc(_$hash, uploadStatus.hashCode);
    _$hash = $jc(_$hash, uploadedAt.hashCode);
    _$hash = $jc(_$hash, fileSizeBytes.hashCode);
    _$hash = $jc(_$hash, etag.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImageResponse')
          ..add('id', id)
          ..add('doctorId', doctorId)
          ..add('patientId', patientId)
          ..add('consultationId', consultationId)
          ..add('s3Key', s3Key)
          ..add('type', type)
          ..add('bodyRegion', bodyRegion)
          ..add('coordX', coordX)
          ..add('coordY', coordY)
          ..add('uploadStatus', uploadStatus)
          ..add('uploadedAt', uploadedAt)
          ..add('fileSizeBytes', fileSizeBytes)
          ..add('etag', etag)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class ImageResponseBuilder
    implements Builder<ImageResponse, ImageResponseBuilder> {
  _$ImageResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _doctorId;
  String? get doctorId => _$this._doctorId;
  set doctorId(String? doctorId) => _$this._doctorId = doctorId;

  String? _patientId;
  String? get patientId => _$this._patientId;
  set patientId(String? patientId) => _$this._patientId = patientId;

  String? _consultationId;
  String? get consultationId => _$this._consultationId;
  set consultationId(String? consultationId) =>
      _$this._consultationId = consultationId;

  String? _s3Key;
  String? get s3Key => _$this._s3Key;
  set s3Key(String? s3Key) => _$this._s3Key = s3Key;

  String? _type;
  String? get type => _$this._type;
  set type(String? type) => _$this._type = type;

  String? _bodyRegion;
  String? get bodyRegion => _$this._bodyRegion;
  set bodyRegion(String? bodyRegion) => _$this._bodyRegion = bodyRegion;

  num? _coordX;
  num? get coordX => _$this._coordX;
  set coordX(num? coordX) => _$this._coordX = coordX;

  num? _coordY;
  num? get coordY => _$this._coordY;
  set coordY(num? coordY) => _$this._coordY = coordY;

  String? _uploadStatus;
  String? get uploadStatus => _$this._uploadStatus;
  set uploadStatus(String? uploadStatus) => _$this._uploadStatus = uploadStatus;

  DateTime? _uploadedAt;
  DateTime? get uploadedAt => _$this._uploadedAt;
  set uploadedAt(DateTime? uploadedAt) => _$this._uploadedAt = uploadedAt;

  int? _fileSizeBytes;
  int? get fileSizeBytes => _$this._fileSizeBytes;
  set fileSizeBytes(int? fileSizeBytes) =>
      _$this._fileSizeBytes = fileSizeBytes;

  String? _etag;
  String? get etag => _$this._etag;
  set etag(String? etag) => _$this._etag = etag;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ImageResponseBuilder() {
    ImageResponse._defaults(this);
  }

  ImageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _doctorId = $v.doctorId;
      _patientId = $v.patientId;
      _consultationId = $v.consultationId;
      _s3Key = $v.s3Key;
      _type = $v.type;
      _bodyRegion = $v.bodyRegion;
      _coordX = $v.coordX;
      _coordY = $v.coordY;
      _uploadStatus = $v.uploadStatus;
      _uploadedAt = $v.uploadedAt;
      _fileSizeBytes = $v.fileSizeBytes;
      _etag = $v.etag;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImageResponse other) {
    _$v = other as _$ImageResponse;
  }

  @override
  void update(void Function(ImageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImageResponse build() => _build();

  _$ImageResponse _build() {
    final _$result = _$v ??
        _$ImageResponse._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'ImageResponse', 'id'),
          doctorId: BuiltValueNullFieldError.checkNotNull(
              doctorId, r'ImageResponse', 'doctorId'),
          patientId: BuiltValueNullFieldError.checkNotNull(
              patientId, r'ImageResponse', 'patientId'),
          consultationId: consultationId,
          s3Key: BuiltValueNullFieldError.checkNotNull(
              s3Key, r'ImageResponse', 's3Key'),
          type: type,
          bodyRegion: bodyRegion,
          coordX: coordX,
          coordY: coordY,
          uploadStatus: BuiltValueNullFieldError.checkNotNull(
              uploadStatus, r'ImageResponse', 'uploadStatus'),
          uploadedAt: uploadedAt,
          fileSizeBytes: fileSizeBytes,
          etag: etag,
          createdAt: createdAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
