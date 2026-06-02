// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers = (Serializers().toBuilder()
      ..add(AuthLoginRequest.serializer)
      ..add(AuthTokenResponse.serializer)
      ..add(ConsultationCreateRequest.serializer)
      ..add(ConsultationResponse.serializer)
      ..add(DiseaseCreateRequest.serializer)
      ..add(DiseaseResponse.serializer)
      ..add(DoctorCreateRequest.serializer)
      ..add(DoctorDashboardPreferencesRequest.serializer)
      ..add(DoctorPreferencesRequest.serializer)
      ..add(DoctorPreferencesResponse.serializer)
      ..add(DoctorResponse.serializer)
      ..add(HTTPValidationError.serializer)
      ..add(ImageConfirmUploadResponse.serializer)
      ..add(ImagePresignedUrlRequest.serializer)
      ..add(ImagePresignedUrlResponse.serializer)
      ..add(ImageResponse.serializer)
      ..add(LesionCreateRequest.serializer)
      ..add(LesionResponse.serializer)
      ..add(LesionUpdateRequest.serializer)
      ..add(LocationInner.serializer)
      ..add(MedicationCreateRequest.serializer)
      ..add(MedicationResponse.serializer)
      ..add(PatientCreateRequest.serializer)
      ..add(PatientResponse.serializer)
      ..add(PatientUpdateRequest.serializer)
      ..add(ValidationError.serializer)
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(LocationInner)]),
          () => ListBuilder<LocationInner>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ValidationError)]),
          () => ListBuilder<ValidationError>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>()))
    .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
