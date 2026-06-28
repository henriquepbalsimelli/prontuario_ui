import 'package:dio/dio.dart';
import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/continuous_medication.dart';

abstract class ContinuousMedicationsApi {
  Future<List<ContinuousMedication>> listMedications({
    required String patientId,
    String? status,
    String? consultationId,
  });

  Future<ContinuousMedication> createMedication({
    required String patientId,
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  });

  Future<ContinuousMedication> updateMedication({
    required String medicationId,
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  });

  Future<void> deleteMedication(String medicationId);
}

class DioContinuousMedicationsApi implements ContinuousMedicationsApi {
  DioContinuousMedicationsApi({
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
  Future<ContinuousMedication> createMedication({
    required String patientId,
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/continuous-medications',
      data: _payload(
        name: name,
        dosage: dosage,
        notes: notes,
        status: status,
        consultationId: consultationId,
      ),
    );
    return _requireMedication(
      response.data,
      'A API respondeu sem os dados da medicação.',
    );
  }

  @override
  Future<void> deleteMedication(String medicationId) async {
    await _authorizedDio.delete<void>('/continuous-medications/$medicationId');
  }

  @override
  Future<List<ContinuousMedication>> listMedications({
    required String patientId,
    String? status,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/continuous-medications',
      queryParameters: <String, dynamic>{
        if (status != null && status.isNotEmpty) 'status': status,
        if (consultationId != null && consultationId.isNotEmpty)
          'consultation_id': consultationId,
      },
    );
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ContinuousMedication.fromJson)
        .toList();
  }

  @override
  Future<ContinuousMedication> updateMedication({
    required String medicationId,
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/continuous-medications/$medicationId',
      data: _payload(
        name: name,
        dosage: dosage,
        notes: notes,
        status: status,
        consultationId: consultationId,
      ),
    );
    return _requireMedication(
      response.data,
      'A API respondeu sem os dados da medicação atualizada.',
    );
  }

  Map<String, dynamic> _payload({
    required String name,
    String? dosage,
    String? notes,
    required String status,
    String? consultationId,
  }) {
    return <String, dynamic>{
      'name': name,
      'dosage': _normalizeNullable(dosage),
      'notes': _normalizeNullable(notes),
      'status': status,
      'consultation_id': _normalizeNullable(consultationId),
    };
  }

  ContinuousMedication _requireMedication(
    Map<String, dynamic>? data,
    String fallback,
  ) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return ContinuousMedication.fromJson(data);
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
      throw StateError('Sessão indisponível para carregar medicações.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
