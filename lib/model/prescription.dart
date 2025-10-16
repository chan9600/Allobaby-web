import 'package:savemom/utils/date_time.dart';

class PrescriptionModel {
  final String? id;

  final String? imageUrl;
  final String? description;
  final DateTime? createdAt;
  final List<PrescriptionMedicine>? medicines;

  PrescriptionModel({
    this.id,

    this.imageUrl,

    this.description,
    this.createdAt,
    this.medicines,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionModel(
      id: json['id'] as String?,
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String?,
      createdAt: json['createdAt'] != null ? formatDateTime(json['createdAt'] as String) : null,
      medicines: (json['medicines'] as List<dynamic>?)
          ?.map((e) => PrescriptionMedicine.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'imageUrl': imageUrl,

        'description': description,
        'createdAt': createdAt?.toIso8601String(),
        'medicines': medicines?.map((e) => e.toJson()).toList(),
      };
}

class PrescriptionMedicine {
  final String? prescriptionId;
  final String? medicineId;
  final String? medicineName;
  final String? dosage;
  final String? id;
  final int? durationDays;
  final String? notes;
  final List<MedicineTiming>? medicine_timings;

  PrescriptionMedicine({
    this.prescriptionId,
    this.medicineId,
    this.medicineName,
    this.dosage,
    this.id,
    this.durationDays,
    this.notes,
    this.medicine_timings,
  });

  factory PrescriptionMedicine.fromJson(Map<String, dynamic> json) {
    return PrescriptionMedicine(
      prescriptionId: json['prescriptionId'] as String?,
      medicineId: json['medicineId'] as String?,
      medicineName: json['medicineName'] as String?,
      dosage: json['dosage'] as String?,
      id: json['id'] as String?,
      durationDays: json['durationDays'] as int?,
      notes: json['notes'] as String?,
      medicine_timings: (json['medicine_timings'] as List<dynamic>?)
          ?.map((e) => MedicineTiming.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'prescriptionId': prescriptionId,
        'medicineId': medicineId,
        'medicineName': medicineName,
        'dosage': dosage,
        'id': id,
        'durationDays': durationDays,
        'notes': notes,
        'timings': medicine_timings?.map((e) => e.toJson()).toList(),
      };
}

class MedicineTiming {
  final String? id;
  final String? prescriptionMedicineId;
  final String? status;
  final DateTime? medicineTakenTime;
  final DateTime? dateTime;

  MedicineTiming({
    this.id,
    this.prescriptionMedicineId,
    this.status,
    this.medicineTakenTime,
    this.dateTime,
  });

  factory MedicineTiming.fromJson(Map<String, dynamic> json) {
    return MedicineTiming(
      id: json['id'] as String?,
      prescriptionMedicineId: json['prescriptionMedicineId'] as String?,
      status: json['status'] as String?,
      medicineTakenTime: json['medicineTakenTime'] != null
          ? formatDateTime(json['medicineTakenTime'] as String)
          : null,
      dateTime: json['dateTime'] != null ? formatDateTime(json['dateTime'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'prescriptionMedicineId': prescriptionMedicineId,
        'status': status,
        'medicineTakenTime': medicineTakenTime?.toIso8601String(),
        'dateTime': dateTime?.toIso8601String(),
      };
}