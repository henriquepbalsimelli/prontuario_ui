import 'package:dio/dio.dart';
import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/text_document.dart';

abstract class TextDocumentsApi {
  Future<List<TextDocument>> listDocuments({required String patientId});

  Future<TextDocument> createFromTemplate({
    required String patientId,
    required String templateId,
    String? title,
    String? body,
    String? consultationId,
  });

  Future<TextDocument> updateDocument({
    required String documentId,
    required String type,
    required String title,
    required String body,
    String? consultationId,
  });

  Future<void> deleteDocument(String documentId);
}

class DioTextDocumentsApi implements TextDocumentsApi {
  DioTextDocumentsApi({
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
  Future<TextDocument> createFromTemplate({
    required String patientId,
    required String templateId,
    String? title,
    String? body,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.post<Map<String, dynamic>>(
      '/patients/$patientId/text-documents/from-template',
      data: <String, dynamic>{
        'template_id': templateId,
        'title': _normalizeNullable(title),
        'body': _normalizeNullable(body),
        'consultation_id': _normalizeNullable(consultationId),
      },
    );
    return _requireDocument(
      response.data,
      'A API respondeu sem os dados do documento.',
    );
  }

  @override
  Future<void> deleteDocument(String documentId) async {
    await _authorizedDio.delete<void>('/text-documents/$documentId');
  }

  @override
  Future<List<TextDocument>> listDocuments({required String patientId}) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/text-documents',
    );
    final data = response.data ?? const <dynamic>[];
    return data.whereType<Map<String, dynamic>>().map(TextDocument.fromJson).toList();
  }

  @override
  Future<TextDocument> updateDocument({
    required String documentId,
    required String type,
    required String title,
    required String body,
    String? consultationId,
  }) async {
    final response = await _authorizedDio.put<Map<String, dynamic>>(
      '/text-documents/$documentId',
      data: <String, dynamic>{
        'type': type,
        'title': title,
        'body': body,
        'consultation_id': _normalizeNullable(consultationId),
      },
    );
    return _requireDocument(
      response.data,
      'A API respondeu sem os dados do documento atualizado.',
    );
  }

  TextDocument _requireDocument(Map<String, dynamic>? data, String fallback) {
    if (data == null) {
      throw DioException(requestOptions: RequestOptions(), error: fallback);
    }
    return TextDocument.fromJson(data);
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
      throw StateError('Sessão indisponível para carregar documentos.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
