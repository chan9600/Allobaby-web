import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/Config/spacings.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/appointment_api.dart';
import 'package:savemom/api/requests/checkup_date_routes.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/allobot/report_button.dart';
import 'package:savemom/features/popups/doctor_list_popup.dart';
import 'package:savemom/features/user/anc_calendar/anc_calendar.dart';
import 'package:savemom/components/skeleton/skeleton_card_list.dart';
import 'package:savemom/features/user/appointment/checkup_loader.dart';
import 'package:savemom/features/user/appointment/create_appointment.dart';
import 'package:savemom/model/appointment/appointment_base.dart';
import 'package:savemom/model/entity.dart';
import 'package:savemom/model/recent_user.dart';

class AiAppointments extends StatefulWidget {
  const AiAppointments({super.key});

  @override
  State<AiAppointments> createState() => _AiAppointmentsState();
}

class _AiAppointmentsState extends State<AiAppointments> {
  @override
  Widget build(BuildContext context) {

    final mainController = Get.find<MainController>();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          _buildStatusCard(mainController.healthData?.pregnancyStatus=="pregnant", context),
          mediumSpacingBox(),
    
          _buildSummaryCard(
            "${mainController.homePageAISummary ?? ''}",
            context),
          mediumSpacingBox(),
          const AncCheckupDates()
        
        
        ],),
      ),
    );
  }
}

  Widget _buildStatusCard(bool isPregnant, BuildContext context) {
    final PrimaryColor = Theme.of(context).primaryColor;

    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isPregnant? Colors.green : PrimaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              isPregnant ? Icons.child_care : Icons.healing,
              size: 40,
              color: Colors.white,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pregnancy Status'.tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPregnant ? 'Pregnant'.tr : 'Not Pregnant'.tr,
                    style:const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


    
  Widget _buildSummaryCard(String summary, BuildContext context) {
    final PrimaryColor = Theme.of(context).primaryColor;
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.summarize, color: PrimaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Summary'.tr,
                      style: TextStyle(
                        fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: PrimaryColor,
                  ),
                ),
                  ],
                ),
                ReportIconButton(response: summary)
              ],
            ),
            const SizedBox(height: 12),
            Text(
              summary.tr,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }


  
class AncCheckupDates extends StatefulWidget {
  const AncCheckupDates({Key? key}) : super(key: key);

  @override
  State<AncCheckupDates> createState() => _AncCheckupDatesState();
}

class _AncCheckupDatesState extends State<AncCheckupDates> {
  @override
  Widget build(BuildContext context) {
    final PrimaryColor = Theme.of(context).primaryColor;
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month, color: PrimaryColor),
                const SizedBox(width: 8),
                Text(
                  'Upcoming ANC Checkups'.tr,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: PrimaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder(
              future: CheckupDateRoutes.getCheckupDates(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SkeletonCardList(isCircleAvatar: true, count: 2);
                } else if (snapshot.hasError) {
                  return Text('Error: \\${snapshot.error}'.tr);
                } else if (!snapshot.hasData || snapshot.data!.items.isEmpty) {
                  return Text('No checkup dates available'.tr);
                }
                final checkupDates = snapshot.data!.items as List<dynamic>;

                List<AncAppointment> appointments = checkupDates.map((e) => AncAppointment.fromJson(e)).toList();
                appointments.sort((a, b) => a.date.compareTo(b.date));

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: appointments.length,
                  separatorBuilder: (context, i) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final date = appointments[index].date;
                    final isPast = date.isBefore(DateTime.now());
                    final isToday = date.day == DateTime.now().day && date.month == DateTime.now().month && date.year == DateTime.now().year;
                    AppointmentANCModel? appointment = appointments[index].appointment;
                    DateTime? completionDate = appointment?.checkup_date;
                    return GestureDetector(
                      onTap: () {

                        Get.to(()=> AncCalendar(userId: Userapi.getUserID()!));
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isToday ? 'Today'.tr : DateFormat('EEEE, dd MMMM').format(date),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isToday ? 'Today'.tr : DateFormat('EEEE, dd MMMM').format(date),
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: completionDate != null && completionDate.isBefore(DateTime.now())
                                        ? Colors.red.withOpacity(0.1)
                                        : Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      (appointment?.status?.capitalize) ??
                                      (
                                      completionDate != null && completionDate.isBefore(DateTime.now())
                                        ? 'Missed'.tr
                                        : 'Upcoming'.tr
                                      )
                                      ,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: completionDate != null && completionDate.isBefore(DateTime.now())
                                          ? Colors.red
                                          : Colors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (appointment != null && appointment.doctor != null && appointment.status == 'scheduled')
                                Row(
                                  children: [
                                    renderUserImage(
                                      appointment.doctor?.image,
                                      18,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        appointment.doctor?.name ?? 'Doctor'.tr,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                      
                                  ],
                                ),
                              if (appointment != null && appointment.doctor != null && appointment.status != 'scheduled')
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundImage: appointment.doctor?.image != null
                                        ? NetworkImage(appointment.doctor!.image!)
                                        : null,
                                      child: appointment.doctor?.image == null
                                        ? const Icon(Icons.person, size: 22)
                                        : null,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      appointment.doctor?.name ?? 'Doctor'.tr,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              if(appointment==null)
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await Get.to(()=> CreateAppointment(
                                      date: date,
                                      ancid: appointments[index].id,
                                    ));
                      
                                    setState(() {
                                      
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6), // Reduced border radius
                                    ),
                                  ),
                                  child:  Text("Book Appointment".tr),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

}