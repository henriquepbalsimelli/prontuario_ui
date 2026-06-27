class PatientExam {
  const PatientExam({
    required this.id,
    required this.patientId,
    required this.name,
    required this.status,
    this.doctorId,
    this.consultationId,
    this.type,
    this.examDate,
    this.resultNotes,
    this.createdAt,
  });

  final String id;
  final String? doctorId;
  final String patientId;
  final String? consultationId;
  final String name;
  final String? type;
  final DateTime? examDate;
  final String status;
  final String? resultNotes;
  final DateTime? createdAt;

  factory PatientExam.fromJson(Map<String, dynamic> json) {
    return PatientExam(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String?,
      patientId: json['patient_id'] as String,
      consultationId: json['consultation_id'] as String?,
      name: json['name'] as String,
      type: json['type'] as String?,
      examDate: _parseDate(json['exam_date']),
      status: json['status'] as String? ?? 'requested',
      resultNotes: json['result_notes'] as String?,
      createdAt: _parseDateTime(json['created_at']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
