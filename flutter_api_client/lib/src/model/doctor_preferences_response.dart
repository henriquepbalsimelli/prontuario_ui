//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'doctor_preferences_response.g.dart';

/// DoctorPreferencesResponse
///
/// Properties:
/// * [doctorId] 
/// * [preferences] 
@BuiltValue()
abstract class DoctorPreferencesResponse implements Built<DoctorPreferencesResponse, DoctorPreferencesResponseBuilder> {
  @BuiltValueField(wireName: r'doctor_id')
  String get doctorId;

  @BuiltValueField(wireName: r'preferences')
  BuiltMap<String, JsonObject?> get preferences;

  DoctorPreferencesResponse._();

  factory DoctorPreferencesResponse([void updates(DoctorPreferencesResponseBuilder b)]) = _$DoctorPreferencesResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DoctorPreferencesResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DoctorPreferencesResponse> get serializer => _$DoctorPreferencesResponseSerializer();
}

class _$DoctorPreferencesResponseSerializer implements PrimitiveSerializer<DoctorPreferencesResponse> {
  @override
  final Iterable<Type> types = const [DoctorPreferencesResponse, _$DoctorPreferencesResponse];

  @override
  final String wireName = r'DoctorPreferencesResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DoctorPreferencesResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'doctor_id';
    yield serializers.serialize(
      object.doctorId,
      specifiedType: const FullType(String),
    );
    yield r'preferences';
    yield serializers.serialize(
      object.preferences,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DoctorPreferencesResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DoctorPreferencesResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'doctor_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.doctorId = valueDes;
          break;
        case r'preferences':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>;
          result.preferences.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DoctorPreferencesResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DoctorPreferencesResponseBuilder();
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

