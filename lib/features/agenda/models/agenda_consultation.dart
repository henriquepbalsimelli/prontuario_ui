import 'package:flutter/foundation.dart';

enum AgendaConsultationStatus { scheduled, completed, cancelled }

AgendaConsultationStatus agendaStatusFromApi(String? value) {
  return switch ((value ?? '').trim().toLowerCase()) {
    'completed' => AgendaConsultationStatus.completed,
    'cancelled' => AgendaConsultationStatus.cancelled,
    _ => AgendaConsultationStatus.scheduled,
  };
}

String agendaStatusToApi(AgendaConsultationStatus value) {
  return switch (value) {
    AgendaConsultationStatus.scheduled => 'scheduled',
    AgendaConsultationStatus.completed => 'completed',
    AgendaConsultationStatus.cancelled => 'cancelled',
  };
}

String agendaStatusLabel(AgendaConsultationStatus value) {
  return switch (value) {
    AgendaConsultationStatus.scheduled => 'Agendada',
    AgendaConsultationStatus.completed => 'Realizada',
    AgendaConsultationStatus.cancelled => 'Cancelada',
  };
}

@immutable
class AgendaConsultation {
  const AgendaConsultation({
    required this.id,
    required this.doctorId,
    required this.patientId,
    required this.status,
    this.patientName,
    this.consultationDate,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.notes,
    this.chiefComplaint,
    this.physicalExam,
    this.conduct,
    this.createdAt,
  });

  final String id;
  final String doctorId;
  final String patientId;
  final String? patientName;
  final DateTime? consultationDate;
  final DateTime? scheduledStartAt;
  final DateTime? scheduledEndAt;
  final String? notes;
  final AgendaConsultationStatus status;
  final String? chiefComplaint;
  final String? physicalExam;
  final String? conduct;
  final DateTime? createdAt;

  String get displayPatientName {
    final normalized = patientName?.trim() ?? '';
    if (normalized.isNotEmpty) {
      return normalized;
    }
    return 'Paciente ${patientId.trim()}';
  }

  String get displayTitle {
    final complaint = chiefComplaint?.trim() ?? '';
    if (complaint.isNotEmpty) {
      return complaint;
    }
    return 'Consulta sem queixa principal';
  }

  DateTime? get effectiveStartAt {
    final scheduled = scheduledStartAt?.toLocal();
    if (scheduled != null) {
      return scheduled;
    }
    final date = consultationDate?.toLocal();
    if (date == null) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, 8);
  }

  DateTime? get effectiveEndAt {
    final scheduled = scheduledEndAt?.toLocal();
    if (scheduled != null) {
      return scheduled;
    }
    final start = effectiveStartAt;
    if (start == null) {
      return null;
    }
    return start.add(const Duration(minutes: 30));
  }

  AgendaConsultation copyWith({
    String? id,
    String? doctorId,
    String? patientId,
    Object? patientName = _sentinel,
    Object? consultationDate = _sentinel,
    Object? scheduledStartAt = _sentinel,
    Object? scheduledEndAt = _sentinel,
    Object? notes = _sentinel,
    AgendaConsultationStatus? status,
    Object? chiefComplaint = _sentinel,
    Object? physicalExam = _sentinel,
    Object? conduct = _sentinel,
    Object? createdAt = _sentinel,
  }) {
    return AgendaConsultation(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      patientId: patientId ?? this.patientId,
      patientName: patientName == _sentinel
          ? this.patientName
          : patientName as String?,
      consultationDate: consultationDate == _sentinel
          ? this.consultationDate
          : consultationDate as DateTime?,
      scheduledStartAt: scheduledStartAt == _sentinel
          ? this.scheduledStartAt
          : scheduledStartAt as DateTime?,
      scheduledEndAt: scheduledEndAt == _sentinel
          ? this.scheduledEndAt
          : scheduledEndAt as DateTime?,
      notes: notes == _sentinel ? this.notes : notes as String?,
      status: status ?? this.status,
      chiefComplaint: chiefComplaint == _sentinel
          ? this.chiefComplaint
          : chiefComplaint as String?,
      physicalExam: physicalExam == _sentinel
          ? this.physicalExam
          : physicalExam as String?,
      conduct: conduct == _sentinel ? this.conduct : conduct as String?,
      createdAt: createdAt == _sentinel
          ? this.createdAt
          : createdAt as DateTime?,
    );
  }
}

@immutable
class AgendaConsultationUpsert {
  const AgendaConsultationUpsert({
    required this.patientId,
    required this.scheduledStartAt,
    required this.scheduledEndAt,
    required this.status,
    this.notes,
    this.chiefComplaint,
    this.physicalExam,
    this.conduct,
  });

  final String patientId;
  final DateTime scheduledStartAt;
  final DateTime scheduledEndAt;
  final AgendaConsultationStatus status;
  final String? notes;
  final String? chiefComplaint;
  final String? physicalExam;
  final String? conduct;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'scheduled_start_at': scheduledStartAt.toUtc().toIso8601String(),
      'scheduled_end_at': scheduledEndAt.toUtc().toIso8601String(),
      'status': agendaStatusToApi(status),
      'notes': notes,
      'chief_complaint': chiefComplaint,
      'physical_exam': physicalExam,
      'conduct': conduct,
    };
  }
}

const Object _sentinel = Object();
