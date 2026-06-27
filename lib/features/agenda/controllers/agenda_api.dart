import 'package:dio/dio.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/agenda_consultation.dart';

abstract class AgendaApi {
  Future<List<AgendaConsultation>> listConsultations({
    required DateTime startAt,
    required DateTime endAt,
    String? status,
  });

  Future<AgendaConsultation> createConsultation({
    required String patientId,
    required AgendaConsultationUpsert payload,
  });

  Future<AgendaConsultation> updateConsultation({
    required String consultationId,
    required AgendaConsultationUpsert payload,
  });
}

class DioAgendaApi implements AgendaApi {
  DioAgendaApi({required AppSessionController sessionController, Dio? dio})
    : _sessionController = sessionController,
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
  Future<List<AgendaConsultation>> listConsultations({
    required DateTime startAt,
    required DateTime endAt,
    String? status,
  }) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/consultations',
      queryParameters: <String, dynamic>{
        'start_at': startAt.toUtc().toIso8601String(),
        'end_at': endAt.toUtc().toIso8601String(),
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
      },
    );
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(_consultationFromMap)
        .toList();
  }

  @override
  Future<AgendaConsultation> createConsultation({
    required String patientId,
    required AgendaConsultationUpsert payload,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/consultations',
      data: payload.toJson(),
    );
    return _requireConsultation(
      response.data,
      fallback: 'A API respondeu sem os dados do agendamento criado.',
    );
  }

  @override
  Future<AgendaConsultation> updateConsultation({
    required String consultationId,
    required AgendaConsultationUpsert payload,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/consultations/$consultationId',
      data: payload.toJson(),
    );
    return _requireConsultation(
      response.data,
      fallback: 'A API respondeu sem os dados do agendamento atualizado.',
    );
  }

  AgendaConsultation _requireConsultation(
    Map<String, dynamic>? data, {
    required String fallback,
  }) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return _consultationFromMap(data);
  }

  AgendaConsultation _consultationFromMap(Map<String, dynamic> data) {
    final patient = data['patient'];
    final patientName = switch (patient) {
      Map<dynamic, dynamic>() when patient['name'] != null =>
        patient['name'].toString(),
      _ => data['patient_name']?.toString(),
    };
    return AgendaConsultation(
      id: data['id'] as String,
      doctorId: data['doctor_id'] as String,
      patientId: data['patient_id'] as String,
      patientName: patientName,
      consultationDate: _parseDateTime(data['consultation_date']),
      scheduledStartAt: _parseDateTime(data['scheduled_start_at']),
      scheduledEndAt: _parseDateTime(data['scheduled_end_at']),
      status: agendaStatusFromApi(data['status'] as String?),
      notes: data['notes'] as String?,
      chiefComplaint: data['chief_complaint'] as String?,
      physicalExam: data['physical_exam'] as String?,
      conduct: data['conduct'] as String?,
      createdAt: _parseDateTime(data['created_at']),
    );
  }

  DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value)?.toLocal();
  }

  Dio get _authorizedDio {
    final session = _sessionController.session;
    if (session == null) {
      throw StateError('Sessão indisponível para carregar agenda.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
