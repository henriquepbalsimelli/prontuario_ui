class ContinuousMedication {
  const ContinuousMedication({
    required this.id,
    required this.patientId,
    required this.name,
    required this.status,
    this.doctorId,
    this.consultationId,
    this.dosage,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? doctorId;
  final String patientId;
  final String? consultationId;
  final String name;
  final String? dosage;
  final String? notes;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isActive => status == 'active';

  factory ContinuousMedication.fromJson(Map<String, dynamic> json) {
    return ContinuousMedication(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String?,
      patientId: json['patient_id'] as String,
      consultationId: json['consultation_id'] as String?,
      name: json['name'] as String,
      dosage: json['dosage'] as String?,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'active',
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}

class ContinuousMedicationDraft {
  const ContinuousMedicationDraft({
    required this.draftKey,
    this.id,
    required this.name,
    this.dosage,
    this.notes,
    required this.active,
  });

  final String draftKey;
  final String? id;
  final String name;
  final String? dosage;
  final String? notes;
  final bool active;

  factory ContinuousMedicationDraft.fromMedication(ContinuousMedication item) {
    return ContinuousMedicationDraft(
      draftKey: item.id,
      id: item.id,
      name: item.name,
      dosage: item.dosage,
      notes: item.notes,
      active: item.isActive,
    );
  }

  ContinuousMedicationDraft copyWith({
    String? draftKey,
    String? id,
    String? name,
    String? dosage,
    String? notes,
    bool? active,
  }) {
    return ContinuousMedicationDraft(
      draftKey: draftKey ?? this.draftKey,
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      notes: notes ?? this.notes,
      active: active ?? this.active,
    );
  }

  bool get isMeaningful {
    return name.trim().isNotEmpty ||
        (dosage ?? '').trim().isNotEmpty ||
        (notes ?? '').trim().isNotEmpty;
  }
}
