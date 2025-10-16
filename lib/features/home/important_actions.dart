import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/text_style.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/user/appointment/appointment_tabs.dart';
import 'package:savemom/features/user/baby/baby_immunization/baby_immunization_list.dart';
import 'package:savemom/features/user/baby_monitoring/baby_monitoring.dart';
import 'package:savemom/features/user/immunization/mother/mother_immunization_list.dart';
import 'package:savemom/features/user/lab_test_checklist/mother_lab_test_checklist.dart';

import 'package:skeletonizer/skeletonizer.dart';

class ImportantActions extends StatelessWidget {
  const ImportantActions({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 2),
              child: Row(
                children: [
                  Icon(Icons.summarize, color: primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    "Important Actions".tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height:16),
            
            SizedBox(
              height: 200,
              child: FutureBuilder(
                future: Userapi.getImportantRemainders(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    // Show skeleton loader for compact reminder cards
                    return Skeletonizer(
                      enabled: true,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        itemCount: 3,
                        separatorBuilder: (context, i) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              leading: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 12,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 36,
                                    height: 10,
                                    color: Colors.grey[300],
                                  ),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 2),
                                  Container(
                                    width: double.infinity,
                                    height: 10,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 80,
                                    height: 8,
                                    color: Colors.grey[300],
                                  ),
                                ],
                              ),
                              trailing: Icon(Icons.arrow_forward_ios, size: 15, color: Colors.grey[300]),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 32, color: Colors.red[300]),
                          const SizedBox(height: 8),
                          Text("Error loading reminders".tr, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                          Text("${snapshot.error}".tr, style: TextStyle(fontSize: 11, color: Colors.grey[500]), textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  } else {
                    final data = snapshot.data;
                    final items = data?.items as List<dynamic>? ?? [];
                    if (items.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline, size: 40, color: Colors.green[300]),
                            const SizedBox(height: 8),
                            Text("All caught up!".tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                            Text("No important reminders at this time".tr, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                          ],
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      itemCount: items.length,
                      separatorBuilder: (context, i) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _buildReminderCard(context, item, primaryColor);
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderCard(BuildContext context, Map<String, dynamic> item, Color primaryColor) {
    final type = item['type'] as String;
    final status = item['status'] as String;
    final detail = item['detail'] as String;
    final dueDateStr = item['due_date'] as String?;
    DateTime? dueDate;
    if (dueDateStr != null) {
      try {
        dueDate = DateTime.parse(dueDateStr);
      } catch (e) {}
    }

    Widget? navwidget;

    IconData icon;
    String typeLabel;
    switch (type) {
      case 'appointment':
        icon = Icons.calendar_today;
        typeLabel = 'Appointment';
        navwidget = AppointmentTabs();
        break;
      case 'mother_immunization':
        icon = Icons.vaccines;
        typeLabel = 'Mother Immunization';
        navwidget = MotherImmunizationList(user_id: Userapi.getUserID()!);
        break;
      case 'baby_immunization':
        icon = Icons.child_care;
        typeLabel = 'Baby Immunization';
        navwidget = BabyMonitoring(userId: Userapi.getUserID()!);
        break;
      case 'lab_test_checklist':
        icon = Icons.science;
        typeLabel = 'Lab Test';
        navwidget = MotherLabTestChecklist(user_id: Userapi.getUserID()!);
        break;
      default:
        icon = Icons.notification_important;
        typeLabel = 'Reminder';
    }
    Color iconColor;
    Color cardColor;
    switch (status) {
      case 'missed':
        iconColor = Colors.red[700]!;
        cardColor = Colors.red[50]!;
        break;
      case 'due':
        iconColor = Colors.orange[800]!;
        cardColor = Colors.orange[50]!;
        break;
      case 'scheduled':
      case 'approved':
        iconColor = primaryColor;
        cardColor = primaryColor.withValues(alpha:  0.08);
        break;
      default:
        iconColor = Colors.grey;
        cardColor = Colors.grey[50]!;
    }
    return GestureDetector(
      onTap: () {
        
        if(navwidget != null) {
          Get.to( navwidget, transition: Transition.rightToLeft);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          title: Row(
            children: [
              Text(
                typeLabel.tr,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[900]),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status.toUpperCase().tr,
                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.2),
                ),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                detail.tr,
                style: TextStyle(fontSize: 12.5, color: Colors.grey[800]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (dueDate != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 13, color: Colors.grey[500]),
                    const SizedBox(width: 3),
                    Text(
                      _formatDueDate(dueDate).tr,
                      style: TextStyle(fontSize: 11.5, color: Colors.grey[600], fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ],
          ),
          trailing: Icon(Icons.arrow_forward_ios, size: 15, color: Colors.grey[300]),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;
    
    if (difference == 0) {
      return "Due today";
    } else if (difference == 1) {
      return "Due tomorrow";
    } else if (difference > 1) {
      return "Due in $difference days";
    } else {
      final daysPast = -difference;
      if (daysPast == 1) {
        return "1 day overdue";
      } else {
        return "$daysPast days overdue";
      }
    }
  }
}