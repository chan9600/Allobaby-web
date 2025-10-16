import 'package:savemom/model/recent_user.dart';
import 'package:savemom/model/time_slots.dart';

class AppointmentBase {
  final String id;
  final UserModel doctor;
  final DateTime appointmentDate;
  final String status;
  final String? reason;
  final TimeSlots? timing;

  AppointmentBase({
    required this.id,
    required this.doctor,
    required this.appointmentDate,
    required this.status,
     this.reason,
     this.timing,
  });

  factory AppointmentBase.fromJson(Map<String, dynamic> json) {
    return AppointmentBase(
      id: json['id'],
      doctor: UserModel.fromJson(json['doctor']),
      appointmentDate: DateTime.parse(json['appointment_date']),
      status: json['status'],
      reason: json['reason']??"No Reason Provided",
      timing: json['timing'] != null
          ? TimeSlots.fromJson(json['timing'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appointment_date': appointmentDate.toIso8601String(),
      'status': status,
      'reason': reason,
      'timing': timing?.toJson(),
    };
  }

  static List<AppointmentBase> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => AppointmentBase.fromJson(json)).toList();
  }
}


