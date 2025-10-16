import 'dart:typed_data';
// import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
// import 'package:pdf/pdf.dart';
import 'package:savemom/model/family_data.dart';
import 'package:savemom/model/health_data.dart';
import 'package:savemom/model/self_screen_model.dart';
import 'package:savemom/features/user/checkup/model/appointment_checkup_model.dart';

Future<Uint8List> generateMedicalReportPdf({
  required String patientId,
  required DateTime date,
  required String title,
  FullAppointmentReport? appointmentData,
  SelfScreeningModel? screeningData,
  FamilyData? familyData,
  HealthData? healthData,
  String? summary,
}) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      build: (context) => [
        pw.Header(level: 0, child: pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
        pw.Text('Date: ${DateFormat('MMMM dd, yyyy').format(date)}'),
        pw.SizedBox(height: 12),
        if (familyData != null) ...[
          pw.Text('Mother Information'.tr, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Name: ${familyData.mother?.name ?? 'Not specified'}'.tr),
      pw.Text('Pregnant: ${healthData?.pregnancyStatus == "pregnant" ? "Yes" : "No"}'),
          pw.Text('BMI: ${_calculateBMI(screeningData).toStringAsFixed(1)}'),
          pw.SizedBox(height: 8),
          pw.Text('Father Information', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Name: ${familyData.father?.name ?? 'Not specified'}'),
        ],
        if (appointmentData != null) ...[
          pw.SizedBox(height: 12),
          pw.Text('Appointment Details', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          if (appointmentData.doctor?.name != null)
            pw.Text('Doctor: ${appointmentData.doctor!.name}'),
          if (appointmentData.checkupDate != null)
            pw.Text('Appointment Date: ${DateFormat('MMMM dd, yyyy').format(appointmentData.checkupDate!)}'),
        pw.Text('Reason: ${appointmentData.reason}'),
          if (appointmentData.healthStatus != null)
            pw.Text('Health Status: ${appointmentData.healthStatus}'),
          if (appointmentData.summary != null)
            pw.Text('Doctor Summary: ${appointmentData.summary}'),
        ],
        if (summary != null)
          pw.Column(children: [
            pw.SizedBox(height: 12),
            pw.Text('Medical Summary', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(summary),
          ]),
        if (screeningData?.symptoms != null && (screeningData?.symptoms?.isNotEmpty ?? false))
          pw.Column(children: [
            pw.SizedBox(height: 12),
            pw.Text('Symptoms', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Wrap(children: screeningData!.symptoms!.map((s) => pw.Container(margin: const pw.EdgeInsets.all(2), child: pw.Text(s))).toList()),
          ]),
        if (screeningData?.vitals != null)
          pw.Column(children: [
            pw.SizedBox(height: 12),
            pw.Text('Vital Signs', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            for (final row in buildVitalRows(screeningData!.vitals)) row,
          ]),

        if (screeningData?.params != null)
          pw.Column(children: [
            pw.SizedBox(height: 12),
            pw.Text('Additional Tests', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            if (screeningData!.params['hemoglobinValue'] != null)
              pw.Text('Hemoglobin Value: ${screeningData.params['hemoglobinValue']} g/dL'),
            if (screeningData.params['sugarPresent'] != null)
              pw.Text('Sugar Present: ${screeningData.params['sugarPresent']}'),
            if (screeningData.params['glucose'] != null)
              pw.Text('Glucose: ${screeningData.params['glucose']} mg/dL'),
            if (screeningData.params['kickCount'] != null)
              pw.Text('Kick Count: ${screeningData.params['kickCount']}'),
            if (screeningData.params['heartRate'] != null)
              pw.Text('Heart Rate: ${screeningData.params['heartRate']} bpm'),
            if (screeningData.params['fetalPresentation'] != null)
              pw.Text('Fetal Presentation: ${screeningData.params['fetalPresentation']}'),
            if (screeningData.params['fetalMovement'] != null)
              pw.Text('Fetal Movement: ${screeningData.params['fetalMovement']}'),
            if (screeningData.params['placenta'] != null)
              pw.Text('Placenta: ${screeningData.params['placenta']}'),
          ]),
      ],
    ),
  );

  return pdf.save();
}

double _calculateBMI(SelfScreeningModel? screeningData) {
  final vitals = screeningData?.vitals;
  if (vitals?.bmiHeight == null || vitals?.bmiWeight == null) {
    return 0.0;
  }
  final heightInMeters = (vitals!.bmiHeight / 100);
  final weightInKg = vitals.bmiWeight;
  return weightInKg / (heightInMeters * heightInMeters);
}

List<pw.Widget> buildVitalRows(dynamic vitals) {
  final List<pw.Widget> rows = [];
  if (vitals == null) return rows;
  final vitalMap = vitals is Map ? vitals : vitals.toJson();
  vitalMap.forEach((key, value) {
    rows.add(
      pw.Text('${formatVitalKey(key)}: $value')
    );
  });
  return rows;
}

String formatVitalKey(String key) {
  // Convert camelCase to Title Case with spaces
  return key.replaceAllMapped(
    RegExp(r'([a-z])([A-Z])'),
    (match) => '${match.group(1)} ${match.group(2)}',
  ).replaceFirst(key[0], key[0].toUpperCase());
}
