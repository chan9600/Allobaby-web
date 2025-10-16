import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/features/user/checkup/model/appointment_checkup_model.dart';

import 'package:savemom/controllers/family_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/user/Vitals/vital_grid_view.dart';
import 'package:savemom/model/family_data.dart';
import 'package:savemom/model/health_data.dart';
import 'package:savemom/model/self_screen_model.dart';
import 'package:savemom/services/ai.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:savemom/features/user/medical_report/pdf_report.dart';
import 'package:share_plus/share_plus.dart';

class MedicalReportPage extends StatefulWidget {
  final FullAppointmentReport? appointmentData;
  final SelfScreeningModel? screeningData;
  final String patientId;

  final DateTime date;
  final String title;


  const MedicalReportPage({
    super.key,
    required this.patientId,
    required this.date,
    this.screeningData,
    this.appointmentData,

    this.title = "Report",
  });

  @override
  State<MedicalReportPage> createState() => _MedicalReportPageState();
}

class _MedicalReportPageState extends State<MedicalReportPage> {
  bool _isLoading = true;
  String _summary = "No Summary Available".tr;
  
  // Controllers
  final MainController _mainController = Get.find<MainController>();
  final FamilyController _familyController = Get.find<FamilyController>();

  @override
  void initState() {
    super.initState();
    _initializeReport();
  }

  Future<void> _initializeReport() async {
    await _generateSummary();
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _generateSummary() async {
    try {
      final prompt = """
        Health Parameters: ${json.encode(widget.screeningData?.params)} 
        Appointment Data: ${widget.appointmentData?.toJson()} 
        Please summarize this medical data in 100 words.
      """.tr;


      String? summary = await Ai.generateSummary(prompt);
      _summary = summary.isNotEmpty ? summary : "No Report Available";
      
      setState(() {
        
      });
    } catch (e) {
      print("Error generating summary: $e".tr);
      _summary = "Summary generation failed".tr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title.tr),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _isLoading ? null : _shareReport,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildFamilyInfo(),
                  _buildAppointmentDetails(),
                  _buildSummarySection(),
                  _buildSymptomsSection(),
                  _buildVitalsSection(),
                  _buildAdditionalTests(),
                  _buildFetalAssessment(),
                  // _buildPrescriptionSection(),
                  // _buildLabRequestsSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              widget.title.tr,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Date'.tr+': ${DateFormat('MMMM dd, yyyy').format(widget.date)}',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const Divider(thickness: 2),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyInfo() {
    return FutureBuilder<FamilyData?>(
      future: _familyController.getMyFamily(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("Error loading family data: ${snapshot.error}".tr),
            ),
          );
        }

        final familyData = snapshot.data;
        if (familyData == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("No family data available".tr),
            ),
          );
        }

        return Column(
          children: [
            _buildMotherInfo(familyData),
            const SizedBox(height: 12),
            _buildFatherInfo(familyData),
          ],
        );
      },
    );
  }

  Widget _buildMotherInfo(FamilyData familyData) {
    final healthData = _mainController.healthData;
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mother Information'.tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Name'.tr, familyData.mother?.name ?? 'Not specified'.tr),
            _buildInfoRow('Pregnant'.tr, _getPregnancyStatus(healthData)),
            _buildInfoRow('BMI', _calculateBMI().toStringAsFixed(1)),
          ],
        ),
      ),
    );
  }

  Widget _buildFatherInfo(FamilyData familyData) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Father Information'.tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Father Name'.tr, familyData.father?.name ?? 'Not specified'.tr),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentDetails() {
    if (widget.appointmentData == null) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Appointment Details'.tr,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            ..._buildAppointmentRows(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAppointmentRows() {
    final rows = <Widget>[];
    final details = widget.appointmentData;

    if (details?.doctor?.name != null) {
      rows.add(_buildDetailRow('Doctor'.tr, details!.doctor!.name));
    }
    if (details?.checkupDate != null) {
      rows.add(_buildDetailRow('Appointment Date'.tr, DateFormat('MMMM dd, yyyy').format(details!.checkupDate!)));
    }
    // if (details.startTime != null && details.endTime != null) {
    //   rows.add(_buildDetailRow('Time'.tr, '${details.startTime} - ${details.endTime}'));
    // }
    if (details?.reason != null) {
      rows.add(_buildDetailRow('Reason'.tr, details!.reason));
    }
    if (details?.healthStatus != null) {
      rows.add(_buildDetailRow('Health Status'.tr, details!.healthStatus!));
    }
    if (details?.summary != null) {
      rows.add(_buildDetailRow('Doctor\'s Summary'.tr, _formatSummary(details!.summary!)));
    }
    // if (details?.nextAppointmentDate != null) {
    //   rows.add(_buildDetailRow('Next Appointment'.tr, details!.nextAppointmentDate!));
    // }

    return rows;
  }

  Widget _buildSummarySection() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.summarize, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Medical Summary'.tr,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Text(_summary.tr),
          ],
        ),
      ),
    );
  }

  Widget _buildSymptomsSection() {
    final symptoms = widget.screeningData?.symptoms;
    if (symptoms == null || symptoms.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: 'Symptoms'.tr,
      icon: Icons.healing,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: symptoms.map((symptom) => Chip(
          label: Text(symptom.tr),
          backgroundColor: Colors.red.shade100,
        )).toList(),
      ),
    );
  }

  Widget _buildVitalsSection() {
    final vitals = widget.screeningData?.vitals;
    if (vitals == null) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: 'Vital Signs'.tr,
      icon: Icons.favorite,
      child: VitalGrid(vitalData: vitals),
    );
  }

  Widget _buildAdditionalTests() {
    final params = widget.screeningData?.params;
    if (params == null) {
      return const SizedBox.shrink();
    }

    final tests = <Widget>[];
    
    if (params['hemoglobinValue'] != null) {
      tests.add(_buildTestRow('Hemoglobin Value'.tr, '${params['hemoglobinValue']} g/dL'));
    }
    if (params['sugarPresent'] != null) {
      tests.add(_buildTestRow('Sugar Present'.tr, params['sugarPresent'].toString()));
    }
    if (params['glucose'] != null) {
      tests.add(_buildTestRow('Glucose'.tr, '${params['glucose']} mg/dL'));
    }

    if (tests.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: 'Additional Tests'.tr,
      icon: Icons.science,
      child: Column(children: tests),
    );
  }

  Widget _buildFetalAssessment() {
    final params = widget.screeningData?.params;
    if (params == null) {
      return const SizedBox.shrink();
    }

    final assessments = <Widget>[];
    
    if (params['kickCount'] != null) {
      assessments.add(_buildTestRow('Kick Count'.tr, params['kickCount'].toString()));
    }
    if (params['heartRate'] != null) {
      assessments.add(_buildTestRow('Heart Rate'.tr, '${params['heartRate']} bpm'));
    }
    if (params['fetalPresentation'] != null) {
      assessments.add(_buildTestRow('Fetal Presentation'.tr, params['fetalPresentation']));
    }
    if (params['fetalMovement'] != null) {
      assessments.add(_buildTestRow('Fetal Movement'.tr, params['fetalMovement']));
    }
    if (params['placenta'] != null) {
      assessments.add(_buildTestRow('Placenta'.tr, params['placenta']));
    }

    if (assessments.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: 'Fetal Assessment'.tr,
      icon: Icons.child_care,
      child: Column(children: assessments),
    );
  }

  // Widget _buildPrescriptionSection() {
  //   final prescriptions = widget.appointmentDetails['prescription'] as List?;
  //   if (prescriptions == null || prescriptions.isEmpty) {
  //     return const SizedBox.shrink();
  //   }

  //   return _buildSection(
  //     title: 'Prescribed Medications'.tr,
  //     icon: Icons.medication,
  //     child: Column(
  //       children: prescriptions.map<Widget>((med) {
  //         if (med is Map) {
  //           return Container(
  //             padding: const EdgeInsets.all(12),
  //             margin: const EdgeInsets.only(bottom: 8),
  //             decoration: BoxDecoration(
  //               color: Colors.blue.shade50,
  //               borderRadius: BorderRadius.circular(8),
  //               border: Border.all(color: Colors.blue.shade200),
  //             ),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   'Medication: ${med['tablets'] ?? 'Unknown'.tr}',
  //                   style: const TextStyle(fontWeight: FontWeight.bold),
  //                 ),
  //                 const SizedBox(height: 4),
  //                 Text('Units per dose: ${med['units'] ?? 'Not specified'.tr}'),
  //                 const SizedBox(height: 4),
  //                 Text('Timings: ${med['Timings'] ?? 'Not specified'.tr}'),
  //               ],
  //             ),
  //           );
  //         }
  //         return ListTile(
  //           title: Text(med.toString()),
  //           leading: const Icon(Icons.medication),
  //         );
  //       }).toList(),
  //     ),
  //   );
  // }

  // Widget _buildLabRequestsSection() {
  //   final labRequests = widget.appointmentDetails['labrequest'] as List?;
  //   if (labRequests == null || labRequests.isEmpty) {
  //     return const SizedBox.shrink();
  //   }

  //   return _buildSection(
  //     title: 'Lab Tests Requested'.tr,
  //     icon: Icons.science,
  //     child: Wrap(
  //       spacing: 8,
  //       runSpacing: 8,
  //       children: labRequests.map<Widget>((test) {
  //         return Chip(
  //           label: Text(test.toString()),
  //           backgroundColor: Colors.green.shade100,
  //         );
  //       }).toList(),
  //     ),
  //   );
  // }

  // Helper Widgets
  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  title.tr,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label.tr,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const Text(': '),
          Expanded(child: Text(value.tr)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.tr,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            value.tr,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTestRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label.tr,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value.tr),
          ),
        ],
      ),
    );
  }

  // Helper Methods
  String _getPregnancyStatus(HealthData? healthData) {
  if (healthData?.pregnancyStatus == "pregnant") {
      return "Yes".tr;
    }
    return "No".tr;
  }

  double _calculateBMI() {
    final vitals = widget.screeningData?.vitals;
    if (vitals?.bmiHeight == null || vitals?.bmiWeight == null) {
      return 0.0;
    }
    
    final heightInMeters = (vitals!.bmiHeight / 100);
    final weightInKg = vitals.bmiWeight;
    return weightInKg / (heightInMeters * heightInMeters);
  }

  String _formatSummary(String? rawSummary) {
    if (rawSummary == null || rawSummary.isEmpty) {
      return "No summary available".tr;
    }
    
    // Add spaces between camelCase words
    return rawSummary.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (match) => '${match.group(1)} ${match.group(2)}',
    );
  }

  Future<void> _shareReport() async {
    try {
      final familyData = await _familyController.getMyFamily();
      final pdfBytes = await generateMedicalReportPdf(
        patientId: widget.patientId,
        date: widget.date,
        title: widget.title,
        appointmentData: widget.appointmentData,
        screeningData: widget.screeningData,
        familyData: familyData,
        healthData: _mainController.healthData,
        summary: _summary,
      );
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/medical_report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';
      final file = await File(filePath).writeAsBytes(pdfBytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Medical Report'.tr);
    } catch (e) {
      Fluttertoast.showToast(msg: "Error sharing report: $e");
    }
  }
}