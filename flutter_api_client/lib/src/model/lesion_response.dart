//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lesion_response.g.dart';

/// LesionResponse
///
/// Properties:
/// * [id] 
/// * [doctorId] 
/// * [patientId] 
/// * [label] 
/// * [bodyRegion] 
/// * [coordX] 
/// * [coordY] 
/// * [status] 
/// * [notes] 
/// * [createdAt] 
@BuiltValue()
abstract class LesionResponse implements Built<LesionResponse, LesionResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'doctor_id')
  String get doctorId;

  @BuiltValueField(wireName: r'patient_id')
  String get patientId;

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

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  LesionResponse._();

  factory LesionResponse([void updates(LesionResponseBuilder b)]) = _$LesionResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LesionResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LesionResponse> get serializer => _$LesionResponseSerializer();
}

class _$LesionResponseSerializer implements PrimitiveSerializer<LesionResponse> {
  @override
  final Iterable<Type> types = const [LesionResponse, _$LesionResponse];

  @override
  final String wireName = r'LesionResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LesionResponse object, {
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
    yield r'label';
    yield object.label == null ? null : serializers.serialize(
      object.label,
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
    yield r'status';
    yield object.status == null ? null : serializers.serialize(
      object.status,
      specifiedType: const FullType.nullable(String),
    );
    yield r'notes';
    yield object.notes == null ? null : serializers.serialize(
      object.notes,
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
    LesionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LesionResponseBuilder result,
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
  LesionResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LesionResponseBuilder();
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

