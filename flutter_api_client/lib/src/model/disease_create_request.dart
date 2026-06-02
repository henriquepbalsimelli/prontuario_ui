//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'disease_create_request.g.dart';

/// DiseaseCreateRequest
///
/// Properties:
/// * [name] 
/// * [cid10] 
/// * [description] 
@BuiltValue()
abstract class DiseaseCreateRequest implements Built<DiseaseCreateRequest, DiseaseCreateRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'cid10')
  String? get cid10;

  @BuiltValueField(wireName: r'description')
  String? get description;

  DiseaseCreateRequest._();

  factory DiseaseCreateRequest([void updates(DiseaseCreateRequestBuilder b)]) = _$DiseaseCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DiseaseCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DiseaseCreateRequest> get serializer => _$DiseaseCreateRequestSerializer();
}

class _$DiseaseCreateRequestSerializer implements PrimitiveSerializer<DiseaseCreateRequest> {
  @override
  final Iterable<Type> types = const [DiseaseCreateRequest, _$DiseaseCreateRequest];

  @override
  final String wireName = r'DiseaseCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DiseaseCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.cid10 != null) {
      yield r'cid10';
      yield serializers.serialize(
        object.cid10,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.description != null) {
      yield r'description';
      yield serializers.serialize(
        object.description,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DiseaseCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DiseaseCreateRequestBuilder result,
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
        case r'cid10':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cid10 = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.description = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DiseaseCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DiseaseCreateRequestBuilder();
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

