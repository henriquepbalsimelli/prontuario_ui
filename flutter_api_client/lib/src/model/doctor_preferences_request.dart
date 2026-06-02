//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:openapi/src/model/doctor_dashboard_preferences_request.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'doctor_preferences_request.g.dart';

/// DoctorPreferencesRequest
///
/// Properties:
/// * [dashboard] 
/// * [theme] 
@BuiltValue()
abstract class DoctorPreferencesRequest implements Built<DoctorPreferencesRequest, DoctorPreferencesRequestBuilder> {
  @BuiltValueField(wireName: r'dashboard')
  DoctorDashboardPreferencesRequest? get dashboard;

  @BuiltValueField(wireName: r'theme')
  String get theme;

  DoctorPreferencesRequest._();

  factory DoctorPreferencesRequest([void updates(DoctorPreferencesRequestBuilder b)]) = _$DoctorPreferencesRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DoctorPreferencesRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DoctorPreferencesRequest> get serializer => _$DoctorPreferencesRequestSerializer();
}

class _$DoctorPreferencesRequestSerializer implements PrimitiveSerializer<DoctorPreferencesRequest> {
  @override
  final Iterable<Type> types = const [DoctorPreferencesRequest, _$DoctorPreferencesRequest];

  @override
  final String wireName = r'DoctorPreferencesRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DoctorPreferencesRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.dashboard != null) {
      yield r'dashboard';
      yield serializers.serialize(
        object.dashboard,
        specifiedType: const FullType(DoctorDashboardPreferencesRequest),
      );
    }
    yield r'theme';
    yield serializers.serialize(
      object.theme,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DoctorPreferencesRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DoctorPreferencesRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'dashboard':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DoctorDashboardPreferencesRequest),
          ) as DoctorDashboardPreferencesRequest;
          result.dashboard.replace(valueDes);
          break;
        case r'theme':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.theme = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DoctorPreferencesRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DoctorPreferencesRequestBuilder();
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

