import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/features/user/appointment/ai_appointments.dart';
import 'package:savemom/features/user/appointment/appointment_list.dart';
import 'package:savemom/features/user/appointment/appointment_list_desktop.dart';

class AppointmentTabs extends StatelessWidget {
  const AppointmentTabs({super.key});

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text('Appointments'.tr),
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              tabs: [
                Tab(
                  text: 'My Appointments'.tr,
                  icon: Icon(Icons.calendar_month_outlined),
                ),
                Tab(
                  text: 'AI Recommendation'.tr,
                  icon: Icon(Icons.smart_toy_outlined),
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  width < 600 ? AppointmentList() : AppointmentsListDesktop(),
                  AiAppointments()
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
