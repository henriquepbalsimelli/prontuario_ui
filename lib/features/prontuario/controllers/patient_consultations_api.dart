import 'package:dio/dio.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/clinical_evolution.dart';

class ConsultationMedicationPayload {
  const ConsultationMedicationPayload({
    this.id,
    required this.name,
    this.dosage,
    this.notes,
    required this.active,
  });

  final String? id;
  final String name;
  final String? dosage;
  final String? notes;
  final bool active;
}

class ConsultationUpsertPayload {
  const ConsultationUpsertPayload({
    this.consultationDate,
    this.diagnosis,
    this.notes,
    this.chiefComplaint,
    this.physicalExam,
    this.conduct,
    this.medicalHistoryBody,
    this.continuousMedications = const <ConsultationMedicationPayload>[],
  });

  final Date? consultationDate;
  final String? diagnosis;
  final String? notes;
  final String? chiefComplaint;
  final String? physicalExam;
  final String? conduct;
  final String? medicalHistoryBody;
  final List<ConsultationMedicationPayload> continuousMedications;
}

abstract class PatientConsultationsApi {
  Future<List<ConsultationResponse>> listConsultations({
    required String patientId,
    required int page,
    required int pageSize,
  });

  Future<ConsultationResponse> getConsultation(String consultationId);

  Future<ConsultationResponse> createConsultation({
    required String patientId,
    required ConsultationUpsertPayload payload,
  });

  Future<ConsultationResponse> copyLatestConsultation({
    required String patientId,
  });

  Future<ConsultationResponse> updateConsultation({
    required String consultationId,
    required ConsultationUpsertPayload payload,
  });

  Future<List<ClinicalEvolution>> listLinkedEvolutions({
    required String consultationId,
  });
}

class DioPatientConsultationsApi implements PatientConsultationsApi {
  DioPatientConsultationsApi({
    required AppSessionController sessionController,
    Dio? dio,
  }) : _sessionController = sessionController,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: apiBaseUrl,
               connectTimeout: const Duration(seconds: 8),
               receiveTimeout: const Duration(seconds: 8),
               sendTimeout: const Duration(seconds: 8),
             ),
           );

  final AppSessionController _sessionController;
  final Dio _dio;

  @override
  Future<ConsultationResponse> createConsultation({
    required String patientId,
    required ConsultationUpsertPayload payload,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/consultations',
      data: _serializePayload(payload),
    );
    return _requireConsultationResponse(
      response.data,
      fallback: 'A API respondeu sem os dados da consulta criada.',
    );
  }

  @override
  Future<ConsultationResponse> getConsultation(String consultationId) async {
    final response = await _authorizedDio.get<Map<String, dynamic>>(
      '/consultations/$consultationId',
    );
    return _requireConsultationResponse(
      response.data,
      fallback: 'A API respondeu sem os dados da consulta.',
    );
  }

  @override
  Future<ConsultationResponse> copyLatestConsultation({
    required String patientId,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/consultations/copy-latest',
    );
    return _requireConsultationResponse(
      response.data,
      fallback: 'A API respondeu sem os dados da consulta copiada.',
    );
  }

  @override
  Future<List<ClinicalEvolution>> listLinkedEvolutions({
    required String consultationId,
  }) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/consultations/$consultationId/evolutions',
    );
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ClinicalEvolution.fromJson)
        .toList();
  }

  @override
  Future<List<ConsultationResponse>> listConsultations({
    required String patientId,
    required int page,
    required int pageSize,
  }) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/consultations',
      queryParameters: <String, dynamic>{'page': page, 'page_size': pageSize},
    );
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(_requireConsultationResponseFromMap)
        .toList();
  }

  @override
  Future<ConsultationResponse> updateConsultation({
    required String consultationId,
    required ConsultationUpsertPayload payload,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/consultations/$consultationId',
      data: _serializePayload(payload),
    );
    return _requireConsultationResponse(
      response.data,
      fallback: 'A API respondeu sem os dados da consulta atualizada.',
    );
  }

  ConsultationResponse _requireConsultationResponse(
    Map<String, dynamic>? data, {
    required String fallback,
  }) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return _requireConsultationResponseFromMap(data);
  }

  ConsultationResponse _requireConsultationResponseFromMap(
    Map<String, dynamic> data,
  ) {
    final dateString = data['consultation_date'] as String?;
    return ConsultationResponse(
      (b) => b
        ..id = data['id'] as String
        ..doctorId = data['doctor_id'] as String
        ..patientId = data['patient_id'] as String
        ..consultationDate = dateString == null
            ? null
            : DateTime.parse(dateString).toDate()
        ..diagnosis = data['diagnosis'] as String?
        ..notes = data['notes'] as String?
        ..chiefComplaint = data['chief_complaint'] as String?
        ..physicalExam = data['physical_exam'] as String?
        ..conduct = data['conduct'] as String?
        ..createdAt = _parseDateTime(data['created_at']),
    );
  }

  Map<String, dynamic> _serializePayload(ConsultationUpsertPayload payload) {
    return <String, dynamic>{
      if (payload.consultationDate != null)
        'consultation_date': payload.consultationDate!
            .toDateTime()
            .toIso8601String(),
      'diagnosis': payload.diagnosis,
      'notes': payload.notes,
      'chief_complaint': payload.chiefComplaint,
      'physical_exam': payload.physicalExam,
      'conduct': payload.conduct,
      'medical_history_body': payload.medicalHistoryBody,
      'continuous_medications': payload.continuousMedications
          .map(
            (item) => <String, dynamic>{
              if (item.id != null) 'id': item.id,
              'name': item.name,
              'dosage': item.dosage,
              'notes': item.notes,
              'active': item.active,
            },
          )
          .toList(),
    };
  }

  DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  Dio get _authorizedDio {
    final session = _sessionController.session;
    if (session == null) {
      throw StateError('Sessão indisponível para carregar consultas.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
