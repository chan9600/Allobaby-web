import 'package:uuid/uuid.dart';

class LabRequestModel {
  final String id;
  final String? healthID;
  final String? reason;
  final String priority;
  final String status;
  final String? entityID;
  final String? toUserID;
  final String? appointmentID;
  final String? reportID;
  final String requestType;
  final String? name;

  LabRequestModel({
    required this.id,
    this.healthID,
    this.reason,
    required this.priority,
    required this.status,
    this.entityID,
    this.toUserID,
    this.appointmentID,
    this.reportID,
    required this.requestType,
    this.name,
  });

  factory LabRequestModel.fromJson(Map<String, dynamic> json) {
    return LabRequestModel(
      id: json['id'] as String,
      healthID: json['healthID'] as String?,
      reason: json['reason'] as String?,
      priority: json['priority'] as String,
      status: json['status'] as String,
      entityID: json['entityID'] as String?,
      toUserID: json['toUserID'] as String?,
      appointmentID: json['appointmentID'] as String?,
      reportID: json['reportID'] as String?,
      requestType: json['requestType'] as String,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'healthID': healthID,
      'reason': reason,
      'priority': priority,
      'status': status,
      'entityID': entityID,
      'toUserID': toUserID,
      'appointmentID': appointmentID,
      'reportID': reportID,
      'requestType': requestType,
      'name': name,
    };
  }
}