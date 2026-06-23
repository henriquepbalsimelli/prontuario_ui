//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'auth_token_response.g.dart';

/// AuthTokenResponse
///
/// Properties:
/// * [doctorId] 
/// * [preferences] 
/// * [accessToken] 
/// * [tokenType] 
/// * [expiresIn] 
@BuiltValue()
abstract class AuthTokenResponse implements Built<AuthTokenResponse, AuthTokenResponseBuilder> {
  @BuiltValueField(wireName: r'doctor_id')
  String get doctorId;

  @BuiltValueField(wireName: r'preferences')
  BuiltMap<String, JsonObject?>? get preferences;

  @BuiltValueField(wireName: r'access_token')
  String get accessToken;

  @BuiltValueField(wireName: r'token_type')
  String get tokenType;

  @BuiltValueField(wireName: r'expires_in')
  int get expiresIn;

  AuthTokenResponse._();

  factory AuthTokenResponse([void updates(AuthTokenResponseBuilder b)]) = _$AuthTokenResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuthTokenResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuthTokenResponse> get serializer => _$AuthTokenResponseSerializer();
}

class _$AuthTokenResponseSerializer implements PrimitiveSerializer<AuthTokenResponse> {
  @override
  final Iterable<Type> types = const [AuthTokenResponse, _$AuthTokenResponse];

  @override
  final String wireName = r'AuthTokenResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuthTokenResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'doctor_id';
    yield serializers.serialize(
      object.doctorId,
      specifiedType: const FullType(String),
    );
    if (object.preferences != null) {
      yield r'preferences';
      yield serializers.serialize(
        object.preferences,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
      );
    }
    yield r'access_token';
    yield serializers.serialize(
      object.accessToken,
      specifiedType: const FullType(String),
    );
    yield r'token_type';
    yield serializers.serialize(
      object.tokenType,
      specifiedType: const FullType(String),
    );
    yield r'expires_in';
    yield serializers.serialize(
      object.expiresIn,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AuthTokenResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AuthTokenResponseBuilder result,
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
        case r'access_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accessToken = valueDes;
          break;
        case r'token_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.tokenType = valueDes;
          break;
        case r'expires_in':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresIn = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AuthTokenResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuthTokenResponseBuilder();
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

