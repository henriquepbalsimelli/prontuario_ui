import 'package:dio/dio.dart';
import '../../../app/app_theme.dart';
import '../../../app/session/app_session_controller.dart';
import '../models/timeline_event.dart';

abstract class PatientTimelineApi {
  Future<List<TimelineEvent>> listTimeline({
    required String patientId,
    List<String>? types,
  });
}

class DioPatientTimelineApi implements PatientTimelineApi {
  DioPatientTimelineApi({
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
  Future<List<TimelineEvent>> listTimeline({
    required String patientId,
    List<String>? types,
  }) async {
    final response = await _authorizedDio.get<List<dynamic>>(
      '/patients/$patientId/timeline',
      queryParameters: <String, dynamic>{
        if (types != null && types.isNotEmpty) 'types': types,
      },
    );
    final data = response.data ?? const <dynamic>[];
    return data.whereType<Map<String, dynamic>>().map(TimelineEvent.fromJson).toList();
  }

  Dio get _authorizedDio {
    final session = _sessionController.session;
    if (session == null) {
      throw StateError('Sessão indisponível para carregar a timeline.');
    }
    _dio.options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    return _dio;
  }
}
