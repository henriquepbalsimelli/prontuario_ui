//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:openapi/src/model/image_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'image_confirm_upload_response.g.dart';

/// ImageConfirmUploadResponse
///
/// Properties:
/// * [image] 
@BuiltValue()
abstract class ImageConfirmUploadResponse implements Built<ImageConfirmUploadResponse, ImageConfirmUploadResponseBuilder> {
  @BuiltValueField(wireName: r'image')
  ImageResponse get image;

  ImageConfirmUploadResponse._();

  factory ImageConfirmUploadResponse([void updates(ImageConfirmUploadResponseBuilder b)]) = _$ImageConfirmUploadResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImageConfirmUploadResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImageConfirmUploadResponse> get serializer => _$ImageConfirmUploadResponseSerializer();
}

class _$ImageConfirmUploadResponseSerializer implements PrimitiveSerializer<ImageConfirmUploadResponse> {
  @override
  final Iterable<Type> types = const [ImageConfirmUploadResponse, _$ImageConfirmUploadResponse];

  @override
  final String wireName = r'ImageConfirmUploadResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImageConfirmUploadResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'image';
    yield serializers.serialize(
      object.image,
      specifiedType: const FullType(ImageResponse),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ImageConfirmUploadResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImageConfirmUploadResponseBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImageConfirmUploadResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImageConfirmUploadResponseBuilder();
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

