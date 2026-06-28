import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:openapi/openapi.dart';

import '../app_theme.dart';
import '../navigation/app_module_config.dart';
import 'patient_context.dart';
import 'session_storage.dart';
import 'stored_session.dart';

class AppSessionController extends ChangeNotifier {
  AppSessionController()
    : _openapi = Openapi(
        dio:
            Dio(
                BaseOptions(
                  baseUrl: apiBaseUrl,
                  connectTimeout: const Duration(seconds: 8),
                  receiveTimeout: const Duration(seconds: 8),
                  sendTimeout: const Duration(seconds: 8),
                ),
              )
              ..interceptors.add(
                LogInterceptor(requestBody: true, responseBody: true),
              ),
      );

  final Openapi _openapi;

  StoredSession? _session;
  PatientContext? _selectedPatient;
  List<String> _moduleOrder = defaultModuleOrder;
  bool _isReady = false;
  bool _isAuthenticating = false;

  StoredSession? get session => _session;
  PatientContext? get selectedPatient => _selectedPatient;
  List<String> get moduleOrder => List.unmodifiable(_moduleOrder);
  String get initialModuleRoute => initialRouteForOrder(_moduleOrder);
  bool get isReady => _isReady;
  bool get isAuthenticated => _session != null;
  bool get hasSelectedPatient => _selectedPatient != null;
  bool get isAuthenticating => _isAuthenticating;

  Future<void> restoreSession() async {
    _session = await SessionStorage.load();
    _selectedPatient = await SessionStorage.loadSelectedPatient();
    final savedOrder = await SessionStorage.loadDashboardOrder();
    if (savedOrder != null && savedOrder.isNotEmpty) {
      _moduleOrder = normalizeModuleOrder(savedOrder);
    }
    _isReady = true;
    notifyListeners();
  }

  Future<StoredSession> login({
    required String email,
    required String password,
  }) async {
    _isAuthenticating = true;
    notifyListeners();

    try {
      final request = AuthLoginRequest(
        (b) => b
          ..email = email
          ..password = password,
      );

      final response = await _openapi.getAuthApi().loginAuthLoginPost(
        authLoginRequest: request,
      );
      final token = response.data;

      if (token == null) {
        throw const _AuthException(
          'A API respondeu sem token de autenticação.',
        );
      }

      final session = StoredSession(
        accessToken: token.accessToken,
        tokenType: token.tokenType,
        expiresIn: token.expiresIn,
        email: email,
        doctorId: token.doctorId,
      );

      await SessionStorage.save(session);
      await SessionStorage.clearSelectedPatient();
      _session = session;
      _selectedPatient = null;
      notifyListeners();
      return session;
    } on DioException catch (error) {
      throw _AuthException(_loginErrorMessage(error));
    } finally {
      _isAuthenticating = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await SessionStorage.clear();
    _session = null;
    _selectedPatient = null;
    _moduleOrder = defaultModuleOrder;
    notifyListeners();
  }

  Future<List<PatientContext>> fetchPatients({
    int page = 1,
    int pageSize = 50,
    String? name,
  }) async {
    final currentSession = _session;
    if (currentSession == null) {
      throw const _AuthException(
        'Sessao indisponivel para carregar pacientes.',
      );
    }

    try {
      final response = await _authorizedDio.get<List<dynamic>>(
        '/patients',
        queryParameters: <String, dynamic>{
          'page': page,
          'page_size': pageSize,
          if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        },
      );
      final data = response.data ?? const <dynamic>[];
      return data
          .whereType<Map<String, dynamic>>()
          .map(PatientContext.fromJson)
          .toList();
    } on DioException catch (error) {
      final data = error.response?.data;
      final statusCode = error.response?.statusCode;
      final message = switch (data) {
        Map<dynamic, dynamic>() when data['detail'] != null =>
          data['detail'].toString(),
        _ when error.message != null && error.message!.isNotEmpty =>
          error.message!,
        _ => 'Falha ao carregar pacientes.',
      };
      throw _AuthException(
        statusCode == null ? message : 'Erro $statusCode: $message',
      );
    }
  }

  Future<PatientContext> createPatient({
    required String name,
    DateTime? birthDate,
    String? gender,
    String? phone,
    String? medicalHistory,
    String? notes,
  }) async {
    final currentSession = _session;
    if (currentSession == null) {
      throw const _AuthException(
        'Sessao indisponivel para cadastrar pacientes.',
      );
    }

    try {
      final response = await _authorizedDio.post<Map<String, dynamic>>(
        '/patients',
        data: <String, dynamic>{
          'name': name,
          'birth_date': _formatDate(birthDate),
          'gender': gender,
          'phone': phone,
          'medical_history': medicalHistory,
          'notes': notes,
        },
      );
      final patient = response.data;
      if (patient == null) {
        throw const _AuthException(
          'A API respondeu sem os dados do paciente cadastrado.',
        );
      }

      final context = PatientContext.fromJson(patient);
      _selectedPatient = context;
      await SessionStorage.saveSelectedPatient(context);
      notifyListeners();
      return context;
    } on DioException catch (error) {
      throw _AuthException(_dioMessage(error, 'Falha ao cadastrar paciente.'));
    }
  }

  Future<PatientContext> fetchSelectedPatientDetails() async {
    final patientId = _requireSelectedPatientId();
    final context = await fetchPatientById(patientId);
    _selectedPatient = context;
    await SessionStorage.saveSelectedPatient(context);
    notifyListeners();
    return context;
  }

  Future<PatientContext> fetchPatientById(String patientId) async {
    _requireAuthenticatedSession();

    try {
      final response = await _authorizedDio.get<Map<String, dynamic>>(
        '/patients/$patientId',
      );
      final patient = response.data;
      if (patient == null) {
        throw const _AuthException('A API respondeu sem os dados do paciente.');
      }

      final context = PatientContext.fromJson(patient);
      return context;
    } on DioException catch (error) {
      throw _AuthException(_dioMessage(error, 'Falha ao carregar paciente.'));
    }
  }

  Future<PatientContext> updatePatient({
    required String patientId,
    required String name,
    DateTime? birthDate,
    String? gender,
    String? phone,
    String? medicalHistory,
    String? notes,
  }) async {
    _requireAuthenticatedSession();

    try {
      final response = await _authorizedDio.put<Map<String, dynamic>>(
        '/patients/$patientId',
        data: <String, dynamic>{
          'name': name,
          'birth_date': _formatDate(birthDate),
          'gender': gender,
          'phone': phone,
          'medical_history': medicalHistory,
          'notes': notes,
        },
      );
      final patient = response.data;
      if (patient == null) {
        throw const _AuthException(
          'A API respondeu sem os dados do paciente atualizado.',
        );
      }

      final context = PatientContext.fromJson(patient);
      if (_selectedPatient?.id == context.id) {
        _selectedPatient = context;
        await SessionStorage.saveSelectedPatient(context);
        notifyListeners();
      }
      return context;
    } on DioException catch (error) {
      throw _AuthException(_dioMessage(error, 'Falha ao atualizar paciente.'));
    }
  }

  Future<List<ConsultationResponse>> fetchConsultationsForSelectedPatient({
    int page = 1,
    int pageSize = 20,
  }) async {
    final patientId = _requireSelectedPatientId();

    try {
      final response = await _authorizedDio.get<List<dynamic>>(
        '/patients/$patientId/consultations',
        queryParameters: <String, dynamic>{'page': page, 'page_size': pageSize},
      );
      final data = response.data ?? const <dynamic>[];
      return data
          .whereType<Map<String, dynamic>>()
          .map(_parseConsultationResponse)
          .toList();
    } on DioException catch (error) {
      throw _AuthException(_dioMessage(error, 'Falha ao carregar consultas.'));
    }
  }

  Future<List<ImageResponse>> fetchImagesForSelectedPatient({
    int page = 1,
    int pageSize = 20,
  }) async {
    final currentSession = _requireAuthenticatedSession();
    final patientId = _requireSelectedPatientId();

    try {
      _openapi.setBearerAuth('HTTPBearer', currentSession.accessToken);
      final response = await _openapi
          .getImagesApi()
          .listPatientImagesPatientsPatientIdImagesGet(
            patientId: patientId,
            page: page,
            pageSize: pageSize,
          );
      return response.data?.toList() ?? const [];
    } on DioException catch (error) {
      throw _AuthException(_dioMessage(error, 'Falha ao carregar imagens.'));
    }
  }

  Future<List<LesionResponse>> fetchLesionsForSelectedPatient({
    int page = 1,
    int pageSize = 20,
  }) async {
    final currentSession = _requireAuthenticatedSession();
    final patientId = _requireSelectedPatientId();

    try {
      _openapi.setBearerAuth('HTTPBearer', currentSession.accessToken);
      final response = await _openapi
          .getLesionsApi()
          .listPatientLesionsPatientsPatientIdLesionsGet(
            patientId: patientId,
            page: page,
            pageSize: pageSize,
          );
      return response.data?.toList() ?? const [];
    } on DioException catch (error) {
      throw _AuthException(_dioMessage(error, 'Falha ao carregar lesões.'));
    }
  }

  Future<void> selectPatient(PatientContext patient) async {
    _selectedPatient = patient;
    await SessionStorage.saveSelectedPatient(patient);
    notifyListeners();
  }

  Future<List<PatientContext>> searchPatientsByName(String name) async {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      return const [];
    }

    return fetchPatients(page: 1, pageSize: 10, name: normalized);
  }

  Future<void> clearSelectedPatient() async {
    _selectedPatient = null;
    await SessionStorage.clearSelectedPatient();
    notifyListeners();
  }

  Future<void> updateModuleOrder(List<String> order) async {
    final normalizedOrder = normalizeModuleOrder(order);
    _moduleOrder = normalizedOrder;
    await SessionStorage.saveDashboardOrder(normalizedOrder);
    notifyListeners();

    final currentSession = _session;
    if (currentSession == null) {
      throw const _AuthException(
        'Sessao indisponivel para salvar a preferencia do dashboard.',
      );
    }

    final doctorId =
        currentSession.doctorId ??
        _extractDoctorIdFromJwt(currentSession.accessToken);
    if (doctorId == null || doctorId.isEmpty) {
      throw const _AuthException(
        'Nao foi possivel identificar o medico da sessao atual. Saia e entre novamente para atualizar a sessao.',
      );
    }

    if (currentSession.doctorId != doctorId) {
      _session = StoredSession(
        accessToken: currentSession.accessToken,
        tokenType: currentSession.tokenType,
        expiresIn: currentSession.expiresIn,
        email: currentSession.email,
        doctorId: doctorId,
      );
      await SessionStorage.save(_session!);
      notifyListeners();
    }

    try {
      _openapi.setBearerAuth('HTTPBearer', currentSession.accessToken);
      final request = DoctorPreferencesRequest(
        (b) => b
          ..theme = 'nude-brown'
          ..dashboard.update(
            (dashboard) => dashboard..itemOrder.replace(normalizedOrder),
          ),
      );

      await _openapi
          .getDoctorsApi()
          .updateDoctorPreferencesDoctorsDoctorIdPreferencesPut(
            doctorId: doctorId,
            doctorPreferencesRequest: request,
          );
    } on DioException catch (error) {
      throw _AuthException(
        error.message ?? 'Falha ao salvar as preferências dos marcadores.',
      );
    }
  }

  String? _extractDoctorIdFromJwt(String token) {
    final parts = token.split('.');
    if (parts.length < 2) {
      return null;
    }

    try {
      final payload = parts[1];
      final normalized = base64.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final claims = jsonDecode(decoded);
      if (claims is! Map<String, dynamic>) {
        return null;
      }

      for (final key in ['doctor_id', 'doctorId', 'sub', 'user_id', 'id']) {
        final value = claims[key];
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  StoredSession _requireAuthenticatedSession() {
    final currentSession = _session;
    if (currentSession == null) {
      throw const _AuthException(
        'Sessao indisponivel para carregar dados do paciente.',
      );
    }
    return currentSession;
  }

  String _requireSelectedPatientId() {
    final patient = _selectedPatient;
    if (patient == null) {
      throw const _AuthException(
        'Nenhum paciente selecionado para carregar os dados clinicos.',
      );
    }
    return patient.id;
  }

  String? _formatDate(DateTime? date) {
    if (date == null) {
      return null;
    }
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  ConsultationResponse _parseConsultationResponse(Map<String, dynamic> data) {
    final consultationDate = data['consultation_date'] as String?;
    return ConsultationResponse(
      (b) => b
        ..id = data['id'] as String
        ..doctorId = data['doctor_id'] as String
        ..patientId = data['patient_id'] as String
        ..consultationDate = consultationDate == null
            ? null
            : DateTime.parse(consultationDate).toDate()
        ..diagnosis = data['diagnosis'] as String?
        ..notes = data['notes'] as String?
        ..chiefComplaint = data['chief_complaint'] as String?
        ..physicalExam = data['physical_exam'] as String?
        ..conduct = data['conduct'] as String?
        ..createdAt = _parseDateTime(data['created_at']),
    );
  }

  DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  Dio get _authorizedDio {
    final session = _requireAuthenticatedSession();
    return Dio(
      BaseOptions(
        baseUrl: apiBaseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        sendTimeout: const Duration(seconds: 8),
        headers: <String, dynamic>{
          'Authorization': 'Bearer ${session.accessToken}',
        },
      ),
    );
  }

  String _dioMessage(DioException error, String fallback) {
    final data = error.response?.data;
    final statusCode = error.response?.statusCode;
    final message = switch (data) {
      Map<dynamic, dynamic>() when data['detail'] != null =>
        data['detail'].toString(),
      _ when error.message != null && error.message!.isNotEmpty =>
        error.message!,
      _ => fallback,
    };
    return statusCode == null ? message : 'Erro $statusCode: $message';
  }

  String _loginErrorMessage(DioException error) {
    final statusCode = error.response?.statusCode;

    if (_isConnectionFailure(error)) {
      return 'Nao foi possivel conectar ao servidor. Verifique sua conexao e tente novamente.';
    }

    if (statusCode == 401 || statusCode == 403) {
      return 'E-mail ou senha incorretos. Verifique os dados e tente novamente.';
    }

    if (statusCode == 400 || statusCode == 422) {
      return _extractFriendlyDetail(error.response?.data) ??
          'Revise o e-mail e a senha informados e tente novamente.';
    }

    if (statusCode != null && statusCode >= 500) {
      return 'O servidor encontrou um problema ao processar o login. Tente novamente em alguns instantes.';
    }

    return 'Nao foi possivel entrar agora. Tente novamente em alguns instantes.';
  }

  bool _isConnectionFailure(DioException error) {
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout;
  }

  String? _extractFriendlyDetail(dynamic data) {
    final detail = switch (data) {
      Map<dynamic, dynamic>() => data['detail'],
      _ => null,
    };

    if (detail is String && detail.trim().isNotEmpty) {
      return detail.trim();
    }

    if (detail is List && detail.isNotEmpty) {
      return 'Alguns campos estao invalidos. Revise os dados e tente novamente.';
    }

    return null;
  }
}

class _AuthException implements Exception {
  const _AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
