import 'package:shared_preferences/shared_preferences.dart';

import 'patient_context.dart';
import 'stored_session.dart';

class SessionStorage {
  static const _accessTokenKey = 'session.access_token';
  static const _tokenTypeKey = 'session.token_type';
  static const _expiresInKey = 'session.expires_in';
  static const _emailKey = 'session.email';
  static const _doctorIdKey = 'session.doctor_id';
  static const _dashboardOrderKey = 'preferences.dashboard_order';
  static const _selectedPatientIdKey = 'patient.selected.id';
  static const _selectedPatientNameKey = 'patient.selected.name';
  static const _selectedPatientBirthDateKey = 'patient.selected.birth_date';
  static const _selectedPatientPhoneKey = 'patient.selected.phone';
  static const _selectedPatientGenderKey = 'patient.selected.gender';
  static const _selectedPatientMedicalHistoryKey =
      'patient.selected.medical_history';
  static const _selectedPatientNotesKey = 'patient.selected.notes';

  static Future<void> save(StoredSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, session.accessToken);
    await prefs.setString(_tokenTypeKey, session.tokenType);
    await prefs.setInt(_expiresInKey, session.expiresIn);
    await prefs.setString(_emailKey, session.email);
    if (session.doctorId != null) {
      await prefs.setString(_doctorIdKey, session.doctorId!);
    } else {
      await prefs.remove(_doctorIdKey);
    }
  }

  static Future<StoredSession?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(_accessTokenKey);
    final tokenType = prefs.getString(_tokenTypeKey);
    final expiresIn = prefs.getInt(_expiresInKey);
    final email = prefs.getString(_emailKey);
    final doctorId = prefs.getString(_doctorIdKey);

    if (accessToken == null ||
        tokenType == null ||
        expiresIn == null ||
        email == null) {
      return null;
    }

    return StoredSession(
      accessToken: accessToken,
      tokenType: tokenType,
      expiresIn: expiresIn,
      email: email,
      doctorId: doctorId,
    );
  }

  static Future<void> saveDashboardOrder(List<String> order) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_dashboardOrderKey, order);
  }

  static Future<List<String>?> loadDashboardOrder() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_dashboardOrderKey);
  }

  static Future<void> saveSelectedPatient(PatientContext patient) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedPatientIdKey, patient.id);
    await prefs.setString(_selectedPatientNameKey, patient.name);
    if (patient.birthDate != null) {
      await prefs.setString(
        _selectedPatientBirthDateKey,
        _formatDate(patient.birthDate!),
      );
    } else {
      await prefs.remove(_selectedPatientBirthDateKey);
    }
    if (patient.phone != null) {
      await prefs.setString(_selectedPatientPhoneKey, patient.phone!);
    } else {
      await prefs.remove(_selectedPatientPhoneKey);
    }
    if (patient.gender != null) {
      await prefs.setString(_selectedPatientGenderKey, patient.gender!);
    } else {
      await prefs.remove(_selectedPatientGenderKey);
    }
    if (patient.medicalHistory != null) {
      await prefs.setString(
        _selectedPatientMedicalHistoryKey,
        patient.medicalHistory!,
      );
    } else {
      await prefs.remove(_selectedPatientMedicalHistoryKey);
    }
    if (patient.notes != null) {
      await prefs.setString(_selectedPatientNotesKey, patient.notes!);
    } else {
      await prefs.remove(_selectedPatientNotesKey);
    }
  }

  static Future<PatientContext?> loadSelectedPatient() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_selectedPatientIdKey);
    final name = prefs.getString(_selectedPatientNameKey);
    if (id == null || name == null) {
      return null;
    }

    return PatientContext(
      id: id,
      name: name,
      birthDate: _parseDate(prefs.getString(_selectedPatientBirthDateKey)),
      phone: prefs.getString(_selectedPatientPhoneKey),
      gender: prefs.getString(_selectedPatientGenderKey),
      medicalHistory: prefs.getString(_selectedPatientMedicalHistoryKey),
      notes: prefs.getString(_selectedPatientNotesKey),
    );
  }

  static Future<void> clearSelectedPatient() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedPatientIdKey);
    await prefs.remove(_selectedPatientNameKey);
    await prefs.remove(_selectedPatientBirthDateKey);
    await prefs.remove(_selectedPatientPhoneKey);
    await prefs.remove(_selectedPatientGenderKey);
    await prefs.remove(_selectedPatientMedicalHistoryKey);
    await prefs.remove(_selectedPatientNotesKey);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_tokenTypeKey);
    await prefs.remove(_expiresInKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_doctorIdKey);
    await clearSelectedPatient();
  }

  static DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
