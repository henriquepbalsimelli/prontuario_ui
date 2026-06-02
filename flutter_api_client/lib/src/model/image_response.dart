//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'image_response.g.dart';

/// ImageResponse
///
/// Properties:
/// * [id] 
/// * [doctorId] 
/// * [patientId] 
/// * [consultationId] 
/// * [s3Key] 
/// * [type] 
/// * [bodyRegion] 
/// * [coordX] 
/// * [coordY] 
/// * [uploadStatus] 
/// * [uploadedAt] 
/// * [fileSizeBytes] 
/// * [etag] 
/// * [createdAt] 
@BuiltValue()
abstract class ImageResponse implements Built<ImageResponse, ImageResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'doctor_id')
  String get doctorId;

  @BuiltValueField(wireName: r'patient_id')
  String get patientId;

  @BuiltValueField(wireName: r'consultation_id')
  String? get consultationId;

  @BuiltValueField(wireName: r's3_key')
  String get s3Key;

  @BuiltValueField(wireName: r'type')
  String? get type;

  @BuiltValueField(wireName: r'body_region')
  String? get bodyRegion;

  @BuiltValueField(wireName: r'coord_x')
  num? get coordX;

  @BuiltValueField(wireName: r'coord_y')
  num? get coordY;

  @BuiltValueField(wireName: r'upload_status')
  String get uploadStatus;

  @BuiltValueField(wireName: r'uploaded_at')
  DateTime? get uploadedAt;

  @BuiltValueField(wireName: r'file_size_bytes')
  int? get fileSizeBytes;

  @BuiltValueField(wireName: r'etag')
  String? get etag;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  ImageResponse._();

  factory ImageResponse([void updates(ImageResponseBuilder b)]) = _$ImageResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImageResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImageResponse> get serializer => _$ImageResponseSerializer();
}

class _$ImageResponseSerializer implements PrimitiveSerializer<ImageResponse> {
  @override
  final Iterable<Type> types = const [ImageResponse, _$ImageResponse];

  @override
  final String wireName = r'ImageResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'doctor_id';
    yield serializers.serialize(
      object.doctorId,
      specifiedType: const FullType(String),
    );
    yield r'patient_id';
    yield serializers.serialize(
      object.patientId,
      specifiedType: const FullType(String),
    );
    yield r'consultation_id';
    yield object.consultationId == null ? null : serializers.serialize(
      object.consultationId,
      specifiedType: const FullType.nullable(String),
    );
    yield r's3_key';
    yield serializers.serialize(
      object.s3Key,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield object.type == null ? null : serializers.serialize(
      object.type,
      specifiedType: const FullType.nullable(String),
    );
    yield r'body_region';
    yield object.bodyRegion == null ? null : serializers.serialize(
      object.bodyRegion,
      specifiedType: const FullType.nullable(String),
    );
    yield r'coord_x';
    yield object.coordX == null ? null : serializers.serialize(
      object.coordX,
      specifiedType: const FullType.nullable(num),
    );
    yield r'coord_y';
    yield object.coordY == null ? null : serializers.serialize(
      object.coordY,
      specifiedType: const FullType.nullable(num),
    );
    yield r'upload_status';
    yield serializers.serialize(
      object.uploadStatus,
      specifiedType: const FullType(String),
    );
    yield r'uploaded_at';
    yield object.uploadedAt == null ? null : serializers.serialize(
      object.uploadedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'file_size_bytes';
    yield object.fileSizeBytes == null ? null : serializers.serialize(
      object.fileSizeBytes,
      specifiedType: const FullType.nullable(int),
    );
    yield r'etag';
    yield object.etag == null ? null : serializers.serialize(
      object.etag,
      specifiedType: const FullType.nullable(String),
    );
    yield r'created_at';
    yield object.createdAt == null ? null : serializers.serialize(
      object.createdAt,
      specifiedType: const FullType.nullable(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ImageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImageResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'doctor_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.doctorId = valueDes;
          break;
        case r'patient_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.patientId = valueDes;
          break;
        case r'consultation_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.consultationId = valueDes;
          break;
        case r's3_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.s3Key = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.type = valueDes;
          break;
        case r'body_region':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.bodyRegion = valueDes;
          break;
        case r'coord_x':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.coordX = valueDes;
          break;
        case r'coord_y':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.coordY = valueDes;
          break;
        case r'upload_status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.uploadStatus = valueDes;
          break;
        case r'uploaded_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.uploadedAt = valueDes;
          break;
        case r'file_size_bytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.fileSizeBytes = valueDes;
          break;
        case r'etag':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.etag = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImageResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImageResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

