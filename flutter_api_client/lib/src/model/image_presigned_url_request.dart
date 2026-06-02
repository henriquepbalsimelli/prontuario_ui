//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'image_presigned_url_request.g.dart';

/// ImagePresignedUrlRequest
///
/// Properties:
/// * [patientId] 
/// * [consultationId] 
/// * [fileName] 
/// * [contentType] 
/// * [imageType] 
/// * [bodyRegion] 
/// * [coordX] 
/// * [coordY] 
@BuiltValue()
abstract class ImagePresignedUrlRequest implements Built<ImagePresignedUrlRequest, ImagePresignedUrlRequestBuilder> {
  @BuiltValueField(wireName: r'patient_id')
  String get patientId;

  @BuiltValueField(wireName: r'consultation_id')
  String? get consultationId;

  @BuiltValueField(wireName: r'file_name')
  String get fileName;

  @BuiltValueField(wireName: r'content_type')
  String get contentType;

  @BuiltValueField(wireName: r'image_type')
  String? get imageType;

  @BuiltValueField(wireName: r'body_region')
  String? get bodyRegion;

  @BuiltValueField(wireName: r'coord_x')
  num? get coordX;

  @BuiltValueField(wireName: r'coord_y')
  num? get coordY;

  ImagePresignedUrlRequest._();

  factory ImagePresignedUrlRequest([void updates(ImagePresignedUrlRequestBuilder b)]) = _$ImagePresignedUrlRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImagePresignedUrlRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImagePresignedUrlRequest> get serializer => _$ImagePresignedUrlRequestSerializer();
}

class _$ImagePresignedUrlRequestSerializer implements PrimitiveSerializer<ImagePresignedUrlRequest> {
  @override
  final Iterable<Type> types = const [ImagePresignedUrlRequest, _$ImagePresignedUrlRequest];

  @override
  final String wireName = r'ImagePresignedUrlRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImagePresignedUrlRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'patient_id';
    yield serializers.serialize(
      object.patientId,
      specifiedType: const FullType(String),
    );
    if (object.consultationId != null) {
      yield r'consultation_id';
      yield serializers.serialize(
        object.consultationId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'file_name';
    yield serializers.serialize(
      object.fileName,
      specifiedType: const FullType(String),
    );
    yield r'content_type';
    yield serializers.serialize(
      object.contentType,
      specifiedType: const FullType(String),
    );
    if (object.imageType != null) {
      yield r'image_type';
      yield serializers.serialize(
        object.imageType,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.bodyRegion != null) {
      yield r'body_region';
      yield serializers.serialize(
        object.bodyRegion,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.coordX != null) {
      yield r'coord_x';
      yield serializers.serialize(
        object.coordX,
        specifiedType: const FullType.nullable(num),
      );
    }
    if (object.coordY != null) {
      yield r'coord_y';
      yield serializers.serialize(
        object.coordY,
        specifiedType: const FullType.nullable(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ImagePresignedUrlRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImagePresignedUrlRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        case r'file_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fileName = valueDes;
          break;
        case r'content_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.contentType = valueDes;
          break;
        case r'image_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.imageType = valueDes;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImagePresignedUrlRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImagePresignedUrlRequestBuilder();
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

