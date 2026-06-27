//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:openapi/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'consultation_response.g.dart';

/// ConsultationResponse
///
/// Properties:
/// * [id]
/// * [doctorId]
/// * [patientId]
/// * [consultationDate]
/// * [diagnosis]
/// * [notes]
/// * [chiefComplaint]
/// * [physicalExam]
/// * [conduct]
/// * [createdAt]
@BuiltValue()
abstract class ConsultationResponse
    implements Built<ConsultationResponse, ConsultationResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'doctor_id')
  String get doctorId;

  @BuiltValueField(wireName: r'patient_id')
  String get patientId;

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

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  ConsultationResponse._();

  factory ConsultationResponse([void updates(ConsultationResponseBuilder b)]) =
      _$ConsultationResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConsultationResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConsultationResponse> get serializer =>
      _$ConsultationResponseSerializer();
}

class _$ConsultationResponseSerializer
    implements PrimitiveSerializer<ConsultationResponse> {
  @override
  final Iterable<Type> types = const [
    ConsultationResponse,
    _$ConsultationResponse
  ];

  @override
  final String wireName = r'ConsultationResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConsultationResponse object, {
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
    yield r'consultation_date';
    yield object.consultationDate == null
        ? null
        : serializers.serialize(
            object.consultationDate,
            specifiedType: const FullType.nullable(Date),
          );
    yield r'diagnosis';
    yield object.diagnosis == null
        ? null
        : serializers.serialize(
            object.diagnosis,
            specifiedType: const FullType.nullable(String),
          );
    yield r'notes';
    yield object.notes == null
        ? null
        : serializers.serialize(
            object.notes,
            specifiedType: const FullType.nullable(String),
          );
    yield r'chief_complaint';
    yield object.chiefComplaint == null
        ? null
        : serializers.serialize(
            object.chiefComplaint,
            specifiedType: const FullType.nullable(String),
          );
    yield r'physical_exam';
    yield object.physicalExam == null
        ? null
        : serializers.serialize(
            object.physicalExam,
            specifiedType: const FullType.nullable(String),
          );
    yield r'conduct';
    yield object.conduct == null
        ? null
        : serializers.serialize(
            object.conduct,
            specifiedType: const FullType.nullable(String),
          );
    yield r'created_at';
    yield object.createdAt == null
        ? null
        : serializers.serialize(
            object.createdAt,
            specifiedType: const FullType.nullable(DateTime),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConsultationResponse object, {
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
    required ConsultationResponseBuilder result,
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
  ConsultationResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConsultationResponseBuilder();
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
