//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'medication_response.g.dart';

/// MedicationResponse
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [activePrinciple] 
/// * [form] 
/// * [notes] 
@BuiltValue()
abstract class MedicationResponse implements Built<MedicationResponse, MedicationResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'active_principle')
  String? get activePrinciple;

  @BuiltValueField(wireName: r'form')
  String? get form;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  MedicationResponse._();

  factory MedicationResponse([void updates(MedicationResponseBuilder b)]) = _$MedicationResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MedicationResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MedicationResponse> get serializer => _$MedicationResponseSerializer();
}

class _$MedicationResponseSerializer implements PrimitiveSerializer<MedicationResponse> {
  @override
  final Iterable<Type> types = const [MedicationResponse, _$MedicationResponse];

  @override
  final String wireName = r'MedicationResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MedicationResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'active_principle';
    yield object.activePrinciple == null ? null : serializers.serialize(
      object.activePrinciple,
      specifiedType: const FullType.nullable(String),
    );
    yield r'form';
    yield object.form == null ? null : serializers.serialize(
      object.form,
      specifiedType: const FullType.nullable(String),
    );
    yield r'notes';
    yield object.notes == null ? null : serializers.serialize(
      object.notes,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MedicationResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MedicationResponseBuilder result,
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
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'active_principle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.activePrinciple = valueDes;
          break;
        case r'form':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.form = valueDes;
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
  MedicationResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MedicationResponseBuilder();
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

