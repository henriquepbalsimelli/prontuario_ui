//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'medication_create_request.g.dart';

/// MedicationCreateRequest
///
/// Properties:
/// * [name] 
/// * [activePrinciple] 
/// * [form] 
/// * [notes] 
@BuiltValue()
abstract class MedicationCreateRequest implements Built<MedicationCreateRequest, MedicationCreateRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'active_principle')
  String? get activePrinciple;

  @BuiltValueField(wireName: r'form')
  String? get form;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  MedicationCreateRequest._();

  factory MedicationCreateRequest([void updates(MedicationCreateRequestBuilder b)]) = _$MedicationCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MedicationCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MedicationCreateRequest> get serializer => _$MedicationCreateRequestSerializer();
}

class _$MedicationCreateRequestSerializer implements PrimitiveSerializer<MedicationCreateRequest> {
  @override
  final Iterable<Type> types = const [MedicationCreateRequest, _$MedicationCreateRequest];

  @override
  final String wireName = r'MedicationCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MedicationCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.activePrinciple != null) {
      yield r'active_principle';
      yield serializers.serialize(
        object.activePrinciple,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.form != null) {
      yield r'form';
      yield serializers.serialize(
        object.form,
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
    MedicationCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MedicationCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
  MedicationCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MedicationCreateRequestBuilder();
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

