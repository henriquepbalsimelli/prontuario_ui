import 'package:dio/dio.dart';
import 'package:openapi/openapi.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/clinical_evolution.dart';

abstract class PatientEvolutionsApi {
  Future<List<ClinicalEvolution>> listEvolutions({
    required String patientId,
    required int page,
    required int pageSize,
  });

  Future<ClinicalEvolution> getEvolution(String evolutionId);

  Future<ClinicalEvolution> createEvolution({
    required String patientId,
    required ClinicalEvolutionUpsert payload,
  });

  Future<ClinicalEvolution> updateEvolution({
    required String evolutionId,
    required ClinicalEvolutionUpsert payload,
  });

  Future<List<ConsultationLinkOption>> listConsultations({
    required String patientId,
  });
}

class DioPatientEvolutionsApi implements PatientEvolutionsApi {
  DioPatientEvolutionsApi({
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
  Future<List<ClinicalEvolution>> listEvolutions({
    required String patientId,
    required int page,
    required int pageSize,
  }) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/evolutions',
      queryParameters: <String, dynamic>{'page': page, 'page_size': pageSize},
    );
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ClinicalEvolution.fromJson)
        .toList();
  }

  @override
  Future<ClinicalEvolution> getEvolution(String evolutionId) async {
    final response = await _authorizedDio.get<Map<String, dynamic>>(
      '/evolutions/$evolutionId',
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: RequestOptions(),
        error: 'A API respondeu sem os dados da evolução.',
      );
    }
    return ClinicalEvolution.fromJson(data);
  }

  @override
  Future<ClinicalEvolution> createEvolution({
    required String patientId,
    required ClinicalEvolutionUpsert payload,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/evolutions',
      data: payload.toJson(),
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: RequestOptions(),
        error: 'A API respondeu sem os dados da evolução criada.',
      );
    }
    return ClinicalEvolution.fromJson(data);
  }

  @override
  Future<ClinicalEvolution> updateEvolution({
    required String evolutionId,
    required ClinicalEvolutionUpsert payload,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/evolutions/$evolutionId',
      data: payload.toJson(),
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: RequestOptions(),
        error: 'A API respondeu sem os dados da evolução atualizada.',
      );
    }
    return ClinicalEvolution.fromJson(data);
  }

  @override
  Future<List<ConsultationLinkOption>> listConsultations({
    required String patientId,
  }) async {
    final results = <ConsultationLinkOption>[];
    var page = 1;
    const pageSize = 20;

    while (true) {
      final items = await _sessionController.fetchConsultationsForSelectedPatient(
        page: page,
        pageSize: pageSize,
      );
      results.addAll(items.map(_toConsultationOption));
      if (items.length < pageSize) {
        break;
      }
      page += 1;
    }

    return results;
  }

  ConsultationLinkOption _toConsultationOption(ConsultationResponse item) {
    final date = item.consultationDate?.toDateTime();
    final title = (item.chiefComplaint ?? '').trim().isNotEmpty
        ? item.chiefComplaint!.trim()
        : 'Consulta sem queixa principal';
    final dateLabel = date == null
        ? 'Sem data'
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    return ConsultationLinkOption(
      id: item.id,
      label: '$dateLabel • $title',
      occurredAt: date,
    );
  }

  Dio get _authorizedDio {
    final session = _sessionController.session;
    if (session == null) {
      throw StateError('Sessão indisponível para carregar evoluções.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
