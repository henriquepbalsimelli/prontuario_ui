//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:openapi/src/date_serializer.dart';
import 'package:openapi/src/model/date.dart';

import 'package:openapi/src/model/auth_login_request.dart';
import 'package:openapi/src/model/auth_token_response.dart';
import 'package:openapi/src/model/consultation_create_request.dart';
import 'package:openapi/src/model/consultation_response.dart';
import 'package:openapi/src/model/disease_create_request.dart';
import 'package:openapi/src/model/disease_response.dart';
import 'package:openapi/src/model/doctor_create_request.dart';
import 'package:openapi/src/model/doctor_dashboard_preferences_request.dart';
import 'package:openapi/src/model/doctor_preferences_request.dart';
import 'package:openapi/src/model/doctor_preferences_response.dart';
import 'package:openapi/src/model/doctor_response.dart';
import 'package:openapi/src/model/http_validation_error.dart';
import 'package:openapi/src/model/image_confirm_upload_response.dart';
import 'package:openapi/src/model/image_presigned_url_request.dart';
import 'package:openapi/src/model/image_presigned_url_response.dart';
import 'package:openapi/src/model/image_response.dart';
import 'package:openapi/src/model/lesion_create_request.dart';
import 'package:openapi/src/model/lesion_response.dart';
import 'package:openapi/src/model/lesion_update_request.dart';
import 'package:openapi/src/model/location_inner.dart';
import 'package:openapi/src/model/medication_create_request.dart';
import 'package:openapi/src/model/medication_response.dart';
import 'package:openapi/src/model/patient_create_request.dart';
import 'package:openapi/src/model/patient_response.dart';
import 'package:openapi/src/model/patient_update_request.dart';
import 'package:openapi/src/model/validation_error.dart';

part 'serializers.g.dart';

@SerializersFor([
  AuthLoginRequest,
  AuthTokenResponse,
  ConsultationCreateRequest,
  ConsultationResponse,
  DiseaseCreateRequest,
  DiseaseResponse,
  DoctorCreateRequest,
  DoctorDashboardPreferencesRequest,
  DoctorPreferencesRequest,
  DoctorPreferencesResponse,
  DoctorResponse,
  HTTPValidationError,
  ImageConfirmUploadResponse,
  ImagePresignedUrlRequest,
  ImagePresignedUrlResponse,
  ImageResponse,
  LesionCreateRequest,
  LesionResponse,
  LesionUpdateRequest,
  LocationInner,
  MedicationCreateRequest,
  MedicationResponse,
  PatientCreateRequest,
  PatientResponse,
  PatientUpdateRequest,
  ValidationError,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ConsultationResponse)]),
        () => ListBuilder<ConsultationResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(String)]),
        () => MapBuilder<String, String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(DiseaseResponse)]),
        () => ListBuilder<DiseaseResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ImageResponse)]),
        () => ListBuilder<ImageResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(LesionResponse)]),
        () => ListBuilder<LesionResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MedicationResponse)]),
        () => ListBuilder<MedicationResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(PatientResponse)]),
        () => ListBuilder<PatientResponse>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
