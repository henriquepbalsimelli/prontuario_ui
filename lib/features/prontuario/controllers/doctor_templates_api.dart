import 'package:dio/dio.dart';
import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/doctor_template.dart';

abstract class DoctorTemplatesApi {
  Future<List<DoctorTemplate>> listTemplates({String? type});

  Future<DoctorTemplate> createTemplate({
    required String title,
    required String type,
    required String body,
  });

  Future<DoctorTemplate> updateTemplate({
    required String templateId,
    required String title,
    required String type,
    required String body,
  });

  Future<void> deleteTemplate(String templateId);
}

class DioDoctorTemplatesApi implements DoctorTemplatesApi {
  DioDoctorTemplatesApi({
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
  Future<DoctorTemplate> createTemplate({
    required String title,
    required String type,
    required String body,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/doctor/templates',
      data: <String, dynamic>{'title': title, 'type': type, 'body': body},
    );
    return _requireTemplate(response.data, 'A API respondeu sem o template criado.');
  }

  @override
  Future<void> deleteTemplate(String templateId) async {
    await _authorizedDio.delete<void>('/doctor/templates/$templateId');
  }

  @override
  Future<List<DoctorTemplate>> listTemplates({String? type}) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/doctor/templates',
      queryParameters: <String, dynamic>{
        if (type != null && type.isNotEmpty) 'type': type,
      },
    );
    final data = response.data ?? const <dynamic>[];
    return data.whereType<Map<String, dynamic>>().map(DoctorTemplate.fromJson).toList();
  }

  @override
  Future<DoctorTemplate> updateTemplate({
    required String templateId,
    required String title,
    required String type,
    required String body,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/doctor/templates/$templateId',
      data: <String, dynamic>{'title': title, 'type': type, 'body': body},
    );
    return _requireTemplate(
      response.data,
      'A API respondeu sem o template atualizado.',
    );
  }

  DoctorTemplate _requireTemplate(Map<String, dynamic>? data, String fallback) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return DoctorTemplate.fromJson(data);
  }

  Dio get _authorizedDio {
    final session = _sessionController.session;
    if (session == null) {
      throw StateError('Sessão indisponível para carregar modelos.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
