class ContinuousMedication {
  const ContinuousMedication({
    required this.id,
    required this.patientId,
    required this.name,
    required this.status,
    this.doctorId,
    this.dosage,
    this.notes,
    this.createdAt,
  });

  final String id;
  final String? doctorId;
  final String patientId;
  final String name;
  final String? dosage;
  final String? notes;
  final String status;
  final DateTime? createdAt;

  bool get isActive => status == 'active';

  factory ContinuousMedication.fromJson(Map<String, dynamic> json) {
    return ContinuousMedication(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String?,
      patientId: json['patient_id'] as String,
      name: json['name'] as String,
      dosage: json['dosage'] as String?,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'active',
      createdAt: _parseDateTime(json['created_at']),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
