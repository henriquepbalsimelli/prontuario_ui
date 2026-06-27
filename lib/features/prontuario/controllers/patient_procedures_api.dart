import 'package:dio/dio.dart';
import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/patient_procedure.dart';

abstract class PatientProceduresApi {
  Future<List<PatientProcedure>> listProcedures({required String patientId});

  Future<PatientProcedure> createProcedure({
    required String patientId,
    required String title,
    DateTime? procedureDate,
    String? description,
    String? notes,
    String? consultationId,
  });

  Future<PatientProcedure> updateProcedure({
    required String procedureId,
    required String title,
    DateTime? procedureDate,
    String? description,
    String? notes,
    String? consultationId,
  });

  Future<void> deleteProcedure(String procedureId);
}

class DioPatientProceduresApi implements PatientProceduresApi {
  DioPatientProceduresApi({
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
  Future<PatientProcedure> createProcedure({
    required String patientId,
    required String title,
    DateTime? procedureDate,
    String? description,
    String? notes,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/procedures',
      data: _payload(
        title: title,
        procedureDate: procedureDate,
        description: description,
        notes: notes,
        consultationId: consultationId,
      ),
    );
    return _requireProcedure(
      response.data,
      'A API respondeu sem os dados do procedimento.',
    );
  }

  @override
  Future<void> deleteProcedure(String procedureId) async {
    await _authorizedDio.delete<void>('/procedures/$procedureId');
  }

  @override
  Future<List<PatientProcedure>> listProcedures({required String patientId}) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/procedures',
    );
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(PatientProcedure.fromJson)
        .toList();
  }

  @override
  Future<PatientProcedure> updateProcedure({
    required String procedureId,
    required String title,
    DateTime? procedureDate,
    String? description,
    String? notes,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/procedures/$procedureId',
      data: _payload(
        title: title,
        procedureDate: procedureDate,
        description: description,
        notes: notes,
        consultationId: consultationId,
      ),
    );
    return _requireProcedure(
      response.data,
      'A API respondeu sem os dados do procedimento atualizado.',
    );
  }

  Map<String, dynamic> _payload({
    required String title,
    DateTime? procedureDate,
    String? description,
    String? notes,
    String? consultationId,
  }) {
    return <String, dynamic>{
      'title': title,
      'procedure_date': _formatDate(procedureDate),
      'description': _normalizeNullable(description),
      'notes': _normalizeNullable(notes),
      'consultation_id': _normalizeNullable(consultationId),
    };
  }

  PatientProcedure _requireProcedure(Map<String, dynamic>? data, String fallback) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return PatientProcedure.fromJson(data);
  }

  String? _formatDate(DateTime? date) {
    if (date == null) {
      return null;
    }
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String? _normalizeNullable(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }

  Dio get _authorizedDio {
    final session = _sessionController.session;
    if (session == null) {
      throw StateError('Sessão indisponível para carregar procedimentos.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
