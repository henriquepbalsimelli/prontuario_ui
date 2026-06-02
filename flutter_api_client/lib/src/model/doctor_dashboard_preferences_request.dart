//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'doctor_dashboard_preferences_request.g.dart';

/// DoctorDashboardPreferencesRequest
///
/// Properties:
/// * [itemOrder] 
@BuiltValue()
abstract class DoctorDashboardPreferencesRequest implements Built<DoctorDashboardPreferencesRequest, DoctorDashboardPreferencesRequestBuilder> {
  @BuiltValueField(wireName: r'item_order')
  BuiltList<String>? get itemOrder;

  DoctorDashboardPreferencesRequest._();

  factory DoctorDashboardPreferencesRequest([void updates(DoctorDashboardPreferencesRequestBuilder b)]) = _$DoctorDashboardPreferencesRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DoctorDashboardPreferencesRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DoctorDashboardPreferencesRequest> get serializer => _$DoctorDashboardPreferencesRequestSerializer();
}

class _$DoctorDashboardPreferencesRequestSerializer implements PrimitiveSerializer<DoctorDashboardPreferencesRequest> {
  @override
  final Iterable<Type> types = const [DoctorDashboardPreferencesRequest, _$DoctorDashboardPreferencesRequest];

  @override
  final String wireName = r'DoctorDashboardPreferencesRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DoctorDashboardPreferencesRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.itemOrder != null) {
      yield r'item_order';
      yield serializers.serialize(
        object.itemOrder,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DoctorDashboardPreferencesRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DoctorDashboardPreferencesRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'item_order':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.itemOrder.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DoctorDashboardPreferencesRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DoctorDashboardPreferencesRequestBuilder();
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

