import 'package:savemom/model/entity.dart';
import 'package:savemom/model/prescription.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/model/vital_data.dart';

class TestReport {
  final Map<String, dynamic>? detail;
  final String? imageUrl;
  final String? reportType;
  final String? description;
  final DateTime createdAt;

  TestReport({
    this.detail,
    this.imageUrl,
    this.reportType,
    this.description,
    required this.createdAt,
  });

  factory TestReport.fromJson(Map<String, dynamic> json) => TestReport(
        detail: json['detail'] as Map<String, dynamic>?,
        imageUrl: json['imageUrl'] as String?,
        reportType: json['report_type'] as String?,
        description: json['description'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'detail': detail,
        'imageUrl': imageUrl,
        'report_type': reportType,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
      };
}

class SelfScreeningModelReport {
  final String id;
  final Map<String, dynamic>? params;
  final TestReport? hemoglobinReport;
  final TestReport? urineTestReport;
  final TestReport? glucoseTestReport;
  final TestReport? fetalTestReport;
  final TestReport? ultrasoundReport;
  final VitalData? vitalData;

  SelfScreeningModelReport({
    required this.id,
    this.params,
    this.hemoglobinReport,
    this.urineTestReport,
    this.glucoseTestReport,
    this.fetalTestReport,
    this.ultrasoundReport,
    this.vitalData,
  });

  factory SelfScreeningModelReport.fromJson(Map<String, dynamic> json) =>
      SelfScreeningModelReport(
        id: json['id'] as String,
        params: json['params'] as Map<String, dynamic>?,
        hemoglobinReport: json['hemoglobinReport'] != null
            ? TestReport.fromJson(json['hemoglobinReport'])
            : null,
        urineTestReport: json['urineTestReport'] != null
            ? TestReport.fromJson(json['urineTestReport'])
            : null,
        glucoseTestReport: json['glucoseTestReport'] != null
            ? TestReport.fromJson(json['glucoseTestReport'])
            : null,
        fetalTestReport: json['fetalTestReport'] != null
            ? TestReport.fromJson(json['fetalTestReport'])
            : null,
        ultrasoundReport: json['ultrasoundReport'] != null
            ? TestReport.fromJson(json['ultrasoundReport'])
            : null,
        vitalData: json['params']?["vitals"] != null ? 
            VitalData.fromJson(json['params']!["vitals"]) : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'params': params,
        'hemoglobinReport': hemoglobinReport?.toJson(),
        'urineTestReport': urineTestReport?.toJson(),
        'glucoseTestReport': glucoseTestReport?.toJson(),
        'fetalTestReport': fetalTestReport?.toJson(),
        'ultrasoundReport': ultrasoundReport?.toJson(),
      };
}


class TimeSlotModel {
  final DateTime availableFrom;
  final DateTime availableTo;

  TimeSlotModel({
    required this.availableFrom,
    required this.availableTo,
  });

  factory TimeSlotModel.fromJson(Map<String, dynamic> json) => TimeSlotModel(
        availableFrom: DateTime.parse(json['available_from']),
        availableTo: DateTime.parse(json['available_to']),
      );

  Map<String, dynamic> toJson() => {
        'available_from': availableFrom.toIso8601String(),
        'available_to': availableTo.toIso8601String(),
      };
}



class BaseAppointmentModel {
  final String id;
  final Entity doctor;
  final DateTime appointmentDate;
  final String status;
  final String? reason;
  final TimeSlotModel timing;

  BaseAppointmentModel({
    required this.id,
    required this.doctor,
    required this.appointmentDate,
    required this.status,
    this.reason,
    required this.timing,
  });

  factory BaseAppointmentModel.fromJson(Map<String, dynamic> json) =>
      BaseAppointmentModel(
        id: json['id'] as String,
        doctor: Entity.fromJson(json['doctor']),
        appointmentDate: DateTime.parse(json['appointment_date']),
        status: json['status'] as String,
        reason: json['reason'] as String?,
        timing: TimeSlotModel.fromJson(json['timing']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctor': doctor.toJson(),
        'appointment_date': appointmentDate.toIso8601String(),
        'status': status,
        'reason': reason,
        'timing': timing.toJson(),
      };
}

class FullAppointmentReport {
  final String reason;
  final bool? isReffered;
  final Entity? refferalDoctor;
  final String? healthStatus;
  final DateTime? checkupDate;
  final String? summary;
  final BaseAppointmentModel? nextAppointment;
  final SelfScreeningModelReport? selfScreening;
  final UserModel? doctor;
  final List<PrescriptionModel>? prescriptions;

  FullAppointmentReport({
    this.isReffered,
    this.refferalDoctor,
    this.healthStatus,
    this.checkupDate,
    this.summary,
    this.nextAppointment,
    this.selfScreening,
    this.doctor,
    this.reason = "",
    this.prescriptions,
});

  factory FullAppointmentReport.fromJson(Map<String, dynamic> json) =>
      FullAppointmentReport(
        isReffered: json['is_reffered'] as bool?,
        refferalDoctor: json['refferal_doctor'] != null
            ? Entity.fromJson(json['refferal_doctor'])
            : null,
        healthStatus: json['healthStatus'] as String?,
        checkupDate: json['checkup_date'] != null
            ? DateTime.parse(json['checkup_date'])
            : null,
        summary: json['summary'] as String?,
        nextAppointment: json['next_appointment'] != null
            ? BaseAppointmentModel.fromJson(json['next_appointment'])
            : null,
        selfScreening: json['self_screening'] != null
            ? SelfScreeningModelReport.fromJson(json['self_screening'])
            : null,

        doctor: json['doctor'] != null
            ? UserModel.fromJson(json['doctor'] as Map<String, dynamic>)
            : null,

        reason: json['reason'] as String? ?? "",
        prescriptions: json['prescriptions'] != null
            ? (json['prescriptions'] as List)
                .map((item) => PrescriptionModel.fromJson(item))
                .toList()
            : [],
      );

  static List<FullAppointmentReport> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => FullAppointmentReport.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toJson() => {
        'is_reffered': isReffered,
        'refferal_doctor': refferalDoctor?.toJson(),
        'healthStatus': healthStatus,
        'checkup_date': checkupDate?.toIso8601String(),
        'summary': summary,
        'next_appointment': nextAppointment?.toJson(),
        'self_screening': selfScreening?.toJson(),
      };
}