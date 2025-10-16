import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/api/requests/prescription_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/image_viewer.dart';
import 'package:savemom/model/prescription.dart';

class ViewPrescription extends StatefulWidget {
  final String prescriptionId;
  const ViewPrescription({super.key, required this.prescriptionId});

  @override
  State<ViewPrescription> createState() => _ViewPrescriptionState();
}

class _ViewPrescriptionState extends State<ViewPrescription> {


  @override
  Widget build(BuildContext context) {

    final primaryColor = Theme.of(context).primaryColor;
    return Scaffold(
      appBar: AppBar(
        title: Text("View Prescription".tr),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<APIResponse>(
          future: PrescriptionApi.getPrescription(widget.prescriptionId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return  Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Text("Error: ${snapshot.error}".tr),
              );
            }
        
            final prescription = snapshot.data!.item;
            PrescriptionModel prescriptionData =
                PrescriptionModel.fromJson(prescription);
        
            return SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: _ImagePreview(
                      imageUrl: prescriptionData.imageUrl,
                    ),
                  ),
                  _buildPrescriptionHeader(prescriptionData),
                  const SizedBox(height: 16),
                  _buildMedicinesList(prescriptionData, primaryColor),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPrescriptionHeader(PrescriptionModel prescription) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (prescription.description != null)
              Text(
                prescription.description!.tr,
                style: const TextStyle(fontSize: 16),
              ),
            if (prescription.createdAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "Created: ${_formatDate(prescription.createdAt!)}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicinesList(PrescriptionModel prescription, Color primaryColor) {
    if (prescription.medicines == null || prescription.medicines!.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text("No medicines prescribed".tr),
          ),
        ),
      );
    }

    return Column(
      children: prescription.medicines!.asMap().entries.map((entry) {
        final index = entry.key;
        final medicine = entry.value;

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Medicine Header
                Row(
                  children: [
                    Icon(
                      Icons.medication,
                      color: primaryColor,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medicine.medicineName ?? "Unknown Medicine".tr,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (medicine.dosage != null)
                            Text(
                              medicine.dosage!.tr,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Medicine Details
                if (medicine.durationDays != null) ...[
                  _buildDetailRow(
                    icon: Icons.calendar_today,
                    label: "Duration",
                    value: "${medicine.durationDays} days",
                    primaryColor: primaryColor,
                  ),
                  const SizedBox(height: 8),
                ],
                
                if (medicine.notes != null && medicine.notes!.isNotEmpty) ...[
                  _buildDetailRow(
                    icon: Icons.note,
                    label: "Notes",
                    value: medicine.notes!,
                    primaryColor: primaryColor,
                  ),
                  const SizedBox(height: 8),
                ],
                
                // Timings Section
                if (medicine.medicine_timings != null && medicine.medicine_timings!.isNotEmpty) ...[
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule, color: primaryColor, size: 20),
                      const SizedBox(width: 8),
                       Text(
                        "Medicine Timings".tr,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTimingsList(medicine.medicine_timings!, primaryColor),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color primaryColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: primaryColor, size: 20),
        const SizedBox(width: 8),
        Text(
          "$label: ".tr,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        Expanded(
          child: Text(
            value.tr,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTimingsList(List<MedicineTiming> timings, Color primaryColor) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: timings.asMap().entries.map((entry) {
          final timing = entry.value;
          final isAlreadyTaken = timing.status?.toLowerCase() == 'taken' ||
              timing.medicineTakenTime != null;

          final timeText = timing.dateTime != null
              ? "${timing.dateTime!.hour.toString().padLeft(2, '0')}:${timing.dateTime!.minute.toString().padLeft(2, '0')}"
              : "--:--";
          final dateText = timing.dateTime != null
              ? _formatDateOnly(timing.dateTime!)
              : "No Date";

          return Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isAlreadyTaken ? Colors.green.shade50 : primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isAlreadyTaken ? Colors.green.shade300 : primaryColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Time with clock icon
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time,
                      color: isAlreadyTaken ? Colors.green : primaryColor,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      timeText.tr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isAlreadyTaken ? Colors.green.shade700 : primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Date with calendar icon
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: isAlreadyTaken ? Colors.green.shade600 : Colors.grey.shade600,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dateText.tr,
                      style: TextStyle(
                        fontSize: 12,
                        color: isAlreadyTaken ? Colors.green.shade600 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                // Status indicator
                if (isAlreadyTaken) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade600,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Taken".tr,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (timing.medicineTakenTime != null)
                    Text(
                      "at ${_formatDateTime(timing.medicineTakenTime!)}".tr,
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.green.shade500,
                      ),
                    ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  String _formatDateOnly(DateTime date) {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));
    if (date.year == today.year && date.month == today.month && date.day == today.day) {
      return "Today";
    } else if (date.year == tomorrow.year && date.month == tomorrow.month && date.day == tomorrow.day) {
      return "Tomorrow";
    } else if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
      return "Yesterday";
    } else {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return "${date.day} ${months[date.month - 1]}";
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }
}

class _ImagePreview extends StatelessWidget {
  final String? imageUrl;

  const _ImagePreview({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (imageUrl != null) {
          showImage(context, imageUrl!);
        }
      },
      child: Container(
        height: MediaQuery.of(context).size.height / 3,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(4),
        ),
        child: imageUrl == null
            ? Center(
                child: Text(
                  "No Image Available".tr,
                  style: const TextStyle(fontSize: 18),
                ),
              )
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (context, error, stackTrace) =>  Center(
                  child: Text("Error loading image".tr),
                ),
              ),
      ),
    );
  }
}