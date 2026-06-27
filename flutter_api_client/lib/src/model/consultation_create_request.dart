//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:openapi/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'consultation_create_request.g.dart';

/// ConsultationCreateRequest
///
/// Properties:
/// * [consultationDate]
/// * [diagnosis]
/// * [notes]
/// * [chiefComplaint]
/// * [physicalExam]
/// * [conduct]
@BuiltValue()
abstract class ConsultationCreateRequest
    implements
        Built<ConsultationCreateRequest, ConsultationCreateRequestBuilder> {
  @BuiltValueField(wireName: r'consultation_date')
  Date? get consultationDate;

  @BuiltValueField(wireName: r'diagnosis')
  String? get diagnosis;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'chief_complaint')
  String? get chiefComplaint;

  @BuiltValueField(wireName: r'physical_exam')
  String? get physicalExam;

  @BuiltValueField(wireName: r'conduct')
  String? get conduct;

  ConsultationCreateRequest._();

  factory ConsultationCreateRequest(
          [void updates(ConsultationCreateRequestBuilder b)]) =
      _$ConsultationCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConsultationCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConsultationCreateRequest> get serializer =>
      _$ConsultationCreateRequestSerializer();
}

class _$ConsultationCreateRequestSerializer
    implements PrimitiveSerializer<ConsultationCreateRequest> {
  @override
  final Iterable<Type> types = const [
    ConsultationCreateRequest,
    _$ConsultationCreateRequest
  ];

  @override
  final String wireName = r'ConsultationCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConsultationCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.consultationDate != null) {
      yield r'consultation_date';
      yield serializers.serialize(
        object.consultationDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.diagnosis != null) {
      yield r'diagnosis';
      yield serializers.serialize(
        object.diagnosis,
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
    if (object.chiefComplaint != null) {
      yield r'chief_complaint';
      yield serializers.serialize(
        object.chiefComplaint,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.physicalExam != null) {
      yield r'physical_exam';
      yield serializers.serialize(
        object.physicalExam,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.conduct != null) {
      yield r'conduct';
      yield serializers.serialize(
        object.conduct,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ConsultationCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object,
            specifiedType: specifiedType)
        .toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConsultationCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'consultation_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.consultationDate = valueDes;
          break;
        case r'diagnosis':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.diagnosis = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'chief_complaint':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.chiefComplaint = valueDes;
          break;
        case r'physical_exam':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.physicalExam = valueDes;
          break;
        case r'conduct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.conduct = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConsultationCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConsultationCreateRequestBuilder();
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
