//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:openapi/src/model/image_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'image_presigned_url_response.g.dart';

/// ImagePresignedUrlResponse
///
/// Properties:
/// * [image] 
/// * [uploadUrl] 
/// * [method] 
/// * [expiresIn] 
/// * [maxUploadSizeMb] 
@BuiltValue()
abstract class ImagePresignedUrlResponse implements Built<ImagePresignedUrlResponse, ImagePresignedUrlResponseBuilder> {
  @BuiltValueField(wireName: r'image')
  ImageResponse get image;

  @BuiltValueField(wireName: r'upload_url')
  String get uploadUrl;

  @BuiltValueField(wireName: r'method')
  String get method;

  @BuiltValueField(wireName: r'expires_in')
  int get expiresIn;

  @BuiltValueField(wireName: r'max_upload_size_mb')
  int get maxUploadSizeMb;

  ImagePresignedUrlResponse._();

  factory ImagePresignedUrlResponse([void updates(ImagePresignedUrlResponseBuilder b)]) = _$ImagePresignedUrlResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImagePresignedUrlResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImagePresignedUrlResponse> get serializer => _$ImagePresignedUrlResponseSerializer();
}

class _$ImagePresignedUrlResponseSerializer implements PrimitiveSerializer<ImagePresignedUrlResponse> {
  @override
  final Iterable<Type> types = const [ImagePresignedUrlResponse, _$ImagePresignedUrlResponse];

  @override
  final String wireName = r'ImagePresignedUrlResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImagePresignedUrlResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'image';
    yield serializers.serialize(
      object.image,
      specifiedType: const FullType(ImageResponse),
    );
    yield r'upload_url';
    yield serializers.serialize(
      object.uploadUrl,
      specifiedType: const FullType(String),
    );
    yield r'method';
    yield serializers.serialize(
      object.method,
      specifiedType: const FullType(String),
    );
    yield r'expires_in';
    yield serializers.serialize(
      object.expiresIn,
      specifiedType: const FullType(int),
    );
    yield r'max_upload_size_mb';
    yield serializers.serialize(
      object.maxUploadSizeMb,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ImagePresignedUrlResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImagePresignedUrlResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'image':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ImageResponse),
          ) as ImageResponse;
          result.image.replace(valueDes);
          break;
        case r'upload_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.uploadUrl = valueDes;
          break;
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.method = valueDes;
          break;
        case r'expires_in':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresIn = valueDes;
          break;
        case r'max_upload_size_mb':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxUploadSizeMb = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImagePresignedUrlResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImagePresignedUrlResponseBuilder();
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

