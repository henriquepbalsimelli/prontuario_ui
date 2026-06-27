import 'package:dio/dio.dart';
import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/patient_exam.dart';

abstract class PatientExamsApi {
  Future<List<PatientExam>> listExams({required String patientId});

  Future<PatientExam> createExam({
    required String patientId,
    required String name,
    String? type,
    DateTime? examDate,
    required String status,
    String? resultNotes,
    String? consultationId,
  });

  Future<PatientExam> updateExam({
    required String examId,
    required String name,
    String? type,
    DateTime? examDate,
    required String status,
    String? resultNotes,
    String? consultationId,
  });

  Future<void> deleteExam(String examId);
}

class DioPatientExamsApi implements PatientExamsApi {
  DioPatientExamsApi({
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
  Future<PatientExam> createExam({
    required String patientId,
    required String name,
    String? type,
    DateTime? examDate,
    required String status,
    String? resultNotes,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/exams',
      data: _payload(
        name: name,
        type: type,
        examDate: examDate,
        status: status,
        resultNotes: resultNotes,
        consultationId: consultationId,
      ),
    );
    return _requireExam(response.data, 'A API respondeu sem os dados do exame.');
  }

  @override
  Future<void> deleteExam(String examId) async {
    await _authorizedDio.delete<void>('/exams/$examId');
  }

  @override
  Future<List<PatientExam>> listExams({required String patientId}) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/exams',
    );
    final data = response.data ?? const <dynamic>[];
    return data.whereType<Map<String, dynamic>>().map(PatientExam.fromJson).toList();
  }

  @override
  Future<PatientExam> updateExam({
    required String examId,
    required String name,
    String? type,
    DateTime? examDate,
    required String status,
    String? resultNotes,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/exams/$examId',
      data: _payload(
        name: name,
        type: type,
        examDate: examDate,
        status: status,
        resultNotes: resultNotes,
        consultationId: consultationId,
      ),
    );
    return _requireExam(
      response.data,
      'A API respondeu sem os dados do exame atualizado.',
    );
  }

  Map<String, dynamic> _payload({
    required String name,
    String? type,
    DateTime? examDate,
    required String status,
    String? resultNotes,
    String? consultationId,
  }) {
    return <String, dynamic>{
      'name': name,
      'type': _normalizeNullable(type),
      'exam_date': _formatDate(examDate),
      'status': status,
      'result_notes': _normalizeNullable(resultNotes),
      'consultation_id': _normalizeNullable(consultationId),
    };
  }

  PatientExam _requireExam(Map<String, dynamic>? data, String fallback) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return PatientExam.fromJson(data);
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
      throw StateError('Sessão indisponível para carregar exames.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
