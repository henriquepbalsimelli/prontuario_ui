import 'package:dio/dio.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/medical_history.dart';

abstract class MedicalHistoriesApi {
  Future<List<MedicalHistory>> listHistories({
    required String patientId,
    String? consultationId,
  });

  Future<MedicalHistory> createHistory({
    required String patientId,
    required String body,
    String? consultationId,
  });

  Future<MedicalHistory> updateHistory({
    required String historyId,
    required String body,
    String? consultationId,
  });

  Future<void> deleteHistory(String historyId);
}

class DioMedicalHistoriesApi implements MedicalHistoriesApi {
  DioMedicalHistoriesApi({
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
  Future<MedicalHistory> createHistory({
    required String patientId,
    required String body,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/medical-histories',
      data: _payload(body: body, consultationId: consultationId),
    );
    return _requireHistory(
      response.data,
      'A API respondeu sem os dados do antecedente criado.',
    );
  }

  @override
  Future<void> deleteHistory(String historyId) async {
    await _authorizedDio.delete<void>('/medical-histories/$historyId');
  }

  @override
  Future<List<MedicalHistory>> listHistories({
    required String patientId,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/medical-histories',
      queryParameters: <String, dynamic>{
        if (consultationId != null && consultationId.isNotEmpty)
          'consultation_id': consultationId,
      },
    );
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(MedicalHistory.fromJson)
        .toList();
  }

  @override
  Future<MedicalHistory> updateHistory({
    required String historyId,
    required String body,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/medical-histories/$historyId',
      data: _payload(body: body, consultationId: consultationId),
    );
    return _requireHistory(
      response.data,
      'A API respondeu sem os dados do antecedente atualizado.',
    );
  }

  Map<String, dynamic> _payload({
    required String body,
    String? consultationId,
  }) {
    return <String, dynamic>{
      'body': body.trim(),
      'consultation_id': _normalizeNullable(consultationId),
    };
  }

  MedicalHistory _requireHistory(Map<String, dynamic>? data, String fallback) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return MedicalHistory.fromJson(data);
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
      throw StateError('Sessão indisponível para carregar antecedentes.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
