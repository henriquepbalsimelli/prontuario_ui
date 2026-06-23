import 'package:flutter/foundation.dart';

const List<String> clinicalEvolutionOriginTypes = <String>[
  'consultation',
  'inpatient_visit',
  'exam_review',
  'phone_contact',
  'telemedicine',
  'procedure',
  'hospital_event',
  'multidisciplinary_discussion',
  'other',
];

const Map<String, String> clinicalEvolutionOriginLabels = <String, String>{
  'consultation': 'Consulta',
  'inpatient_visit': 'Visita hospitalar',
  'exam_review': 'Revisão de exames',
  'phone_contact': 'Contato telefônico',
  'telemedicine': 'Telemedicina',
  'procedure': 'Procedimento',
  'hospital_event': 'Intercorrência hospitalar',
  'multidisciplinary_discussion': 'Discussão multidisciplinar',
  'other': 'Outro',
};

@immutable
class ClinicalEvolution {
  const ClinicalEvolution({
    required this.id,
    required this.doctorId,
    required this.patientId,
    required this.originType,
    required this.content,
    required this.occurredAt,
    this.consultationId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String doctorId;
  final String patientId;
  final String? consultationId;
  final String originType;
  final String content;
  final DateTime occurredAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get originLabel =>
      clinicalEvolutionOriginLabels[originType] ?? originType;

  bool get hasLinkedConsultation =>
      consultationId != null && consultationId!.trim().isNotEmpty;

  ClinicalEvolution copyWith({
    String? id,
    String? doctorId,
    String? patientId,
    Object? consultationId = _sentinel,
    String? originType,
    String? content,
    DateTime? occurredAt,
    Object? createdAt = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    return ClinicalEvolution(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      patientId: patientId ?? this.patientId,
      consultationId: consultationId == _sentinel
          ? this.consultationId
          : consultationId as String?,
      originType: originType ?? this.originType,
      content: content ?? this.content,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt == _sentinel ? this.createdAt : createdAt as DateTime?,
      updatedAt: updatedAt == _sentinel ? this.updatedAt : updatedAt as DateTime?,
    );
  }

  factory ClinicalEvolution.fromJson(Map<String, dynamic> json) {
    return ClinicalEvolution(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String,
      patientId: json['patient_id'] as String,
      consultationId: json['consultation_id'] as String?,
      originType: json['origin_type'] as String,
      content: json['content'] as String? ?? '',
      occurredAt: DateTime.parse(json['occurred_at'] as String),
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

@immutable
class ClinicalEvolutionUpsert {
  const ClinicalEvolutionUpsert({
    required this.originType,
    required this.content,
    required this.occurredAt,
    this.consultationId,
  });

  final String? consultationId;
  final String originType;
  final String content;
  final DateTime occurredAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'consultation_id': consultationId,
      'origin_type': originType,
      'content': content,
      'occurred_at': occurredAt.toIso8601String(),
    };
  }
}

@immutable
class ConsultationLinkOption {
  const ConsultationLinkOption({
    required this.id,
    required this.label,
    this.occurredAt,
  });

  final String id;
  final String label;
  final DateTime? occurredAt;
}

const Object _sentinel = Object();
