//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lesion_update_request.g.dart';

/// LesionUpdateRequest
///
/// Properties:
/// * [label] 
/// * [bodyRegion] 
/// * [coordX] 
/// * [coordY] 
/// * [status] 
/// * [notes] 
@BuiltValue()
abstract class LesionUpdateRequest implements Built<LesionUpdateRequest, LesionUpdateRequestBuilder> {
  @BuiltValueField(wireName: r'label')
  String? get label;

  @BuiltValueField(wireName: r'body_region')
  String? get bodyRegion;

  @BuiltValueField(wireName: r'coord_x')
  num? get coordX;

  @BuiltValueField(wireName: r'coord_y')
  num? get coordY;

  @BuiltValueField(wireName: r'status')
  String? get status;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  LesionUpdateRequest._();

  factory LesionUpdateRequest([void updates(LesionUpdateRequestBuilder b)]) = _$LesionUpdateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LesionUpdateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LesionUpdateRequest> get serializer => _$LesionUpdateRequestSerializer();
}

class _$LesionUpdateRequestSerializer implements PrimitiveSerializer<LesionUpdateRequest> {
  @override
  final Iterable<Type> types = const [LesionUpdateRequest, _$LesionUpdateRequest];

  @override
  final String wireName = r'LesionUpdateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LesionUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.label != null) {
      yield r'label';
      yield serializers.serialize(
        object.label,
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
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.notes != null) {
      yield r'notes';
      yield serializers.serialize(
        object.notes,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    LesionUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LesionUpdateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.label = valueDes;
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LesionUpdateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LesionUpdateRequestBuilder();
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

