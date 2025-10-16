
import 'package:savemom/model/vital_data.dart';
import 'package:savemom/utils/date_time.dart';





class SelfScreeningModel {
  String? id;
  Map<String, dynamic> params = {};
  String? hemoglobinId;
  String? urineTestId;
  String? glucoseId;
  String? fetalTestId;
  String? ultrasoundId;
  DateTime? createdAt;
  String? HealthDataID;
  DateTime? updatedAt;

  List<String>? symptoms;
  VitalData? vitals;

  SelfScreeningModel({
    this.id,
    required this.params,
    this.hemoglobinId,
    this.urineTestId,
    this.glucoseId,
    this.fetalTestId,
    this.ultrasoundId,
    this.createdAt,
    this.HealthDataID,
    this.updatedAt,
    this.symptoms = const [],
    this.vitals
  });

  // From JSON
  factory SelfScreeningModel.fromJson(Map<String, dynamic> json) {
    return SelfScreeningModel(
      id: json['id'],
      params: json.containsKey('params')
          ? Map<String, dynamic>.from(json['params'])
          : {},
      hemoglobinId: json['hemoglobinId'],
      urineTestId: json['urineTestId'],
      glucoseId: json['glucoseId'],
      fetalTestId: json['fetalTestId'],
      ultrasoundId: json['ultrasoundId'],
      createdAt: json["createdAt"] != null ? formatDateTime(json['createdAt']) : null,
      HealthDataID: json['HealthDataID'],
      updatedAt: json['updated']!=null?formatDateTime(json['updated']):null,
      symptoms: json["params"]?['symptoms'] != null
          ? List<String>.from(json.containsKey("params") ? json['params']['symptoms'] ?? [] : [])
          : [],
      vitals: json['params'] != null
          && json['params'].containsKey('vitals')
          ? VitalData.fromJson(json['params']['vitals'])
          : null,
      
    );
  }

  // From JSON List
  static List<SelfScreeningModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => SelfScreeningModel.fromJson(json)).toList();
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,

      'hemoglobinId': hemoglobinId,
      'urineTestId': urineTestId,
      'glucoseId': glucoseId,
      'fetalTestId': fetalTestId,
      'ultrasoundId': ultrasoundId,
      'createdAt': createdAt?.toIso8601String(), // Convert DateTime to ISO string
      'HealthDataID': HealthDataID,
      'updated': updatedAt?.toIso8601String(), // Convert DateTime to ISO string
    };
  }
}
